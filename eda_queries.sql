-- ============================================================
-- Video Game Sales Analysis — EDA Queries
-- Dataset : VGChartz Video Game Sales (Gregory Smith, Kaggle)
-- Source  : vgsales_clean | Coverage: 1980–2016
-- Author  : Lewis FJC
-- ============================================================
-- Analysis Table : vgsales_clean
-- Null Year Rows : 270 rows (1.63% of dataset)
-- Scoping Rule   : Include NULL years for non-temporal aggregates.
--                  Exclude NULL years (WHERE Year IS NOT NULL) for time-based trend queries.
-- ============================================================


-- ============================================================
-- CHAPTER 1: MARKET OVERVIEW
-- ============================================================
-- Objective: Establish the size, structure, and shape of the global video game market across the dataset's full scope.
-- ============================================================


-- Query 1.1 — Dataset Snapshot
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Returns total market size, structural dimensions, and the global market baseline used as benchmark in later chapters.
SELECT 
    -- Total Market Size (Global + Regional Breakdown)
    ROUND(SUM(global_sales), 2)                             AS total_global_sales,
    ROUND(SUM(na_sales), 2)                                 AS total_na_sales,
    ROUND(SUM(eu_sales), 2)                                 AS total_eu_sales,
    ROUND(SUM(jp_sales), 2)                                 AS total_jp_sales,
    ROUND(SUM(other_sales), 2)                              AS total_other_sales,
    -- Structural Dimensions
    -- unique_games counts IP/title only.
    -- unique_games < total_records because of multi-platform releases.
    COUNT(DISTINCT name)                                    AS unique_games,
    COUNT(DISTINCT platform)                                AS unique_platforms,
    -- Includes 'Unknown' as a single distinct catch-all entity.
    COUNT(DISTINCT publisher)                               AS unique_publishers,
    COUNT(DISTINCT genre)                                   AS unique_genres,
    -- Market Baseline
    -- Benchmark for later chapters — any genre, platform, or publisher averaging above 0.78M is outperforming the market.
    ROUND(SUM(global_sales) / COUNT(DISTINCT name), 2)      AS avg_sales_per_unique_game,
    -- Scope & Lifespan Verification
    MIN(year)                                               AS data_start_year,
    MAX(year)                                               AS data_end_year,
    COUNT(*)                                                AS total_records_in_dataset
FROM vgsales_clean;

-- Result:
-- total_global_sales : 8920.07M
-- total_na_sales     : 4392.68M
-- total_eu_sales     : 2434.12M
-- total_jp_sales     : 1290.95M
-- total_other_sales  : 797.73M
-- unique_games       : 11490
-- unique_platforms   : 31
-- unique_publishers  : 579
-- unique_genres      : 12
-- avg_sales_per_game : 0.78M  ← market baseline
-- data_start_year    : 1980
-- data_end_year      : 2016
-- total_records      : 16592


-- ============================================================

-- Query 1.2 — Regional Market Share Breakdown
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Quantifies each region's share of the global market and the volume gap between the two largest Western markets (NA vs EU).
SELECT 
    -- Total Unit Sales by Region (Millions)
    ROUND(SUM(na_sales), 2)                                             AS total_na_sales,
    ROUND(SUM(eu_sales), 2)                                             AS total_eu_sales,
    ROUND(SUM(jp_sales), 2)                                             AS total_jp_sales,
    ROUND(SUM(other_sales), 2)                                          AS total_other_sales,
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    -- Regional Market Share Percentage
    ROUND(SUM(na_sales) / SUM(global_sales) * 100, 2)                   AS na_share_pct,
    ROUND(SUM(eu_sales) / SUM(global_sales) * 100, 2)                   AS eu_share_pct,
    ROUND(SUM(jp_sales) / SUM(global_sales) * 100, 2)                   AS jp_share_pct,
    ROUND(SUM(other_sales) / SUM(global_sales) * 100, 2)                AS other_share_pct,
    -- NA vs EU Gap
    -- Quantifies how much larger the NA market is vs Europe in both absolute volume and percentage point terms.
    ROUND(SUM(na_sales) - SUM(eu_sales), 2)                             AS na_eu_volume_gap,
    ROUND((SUM(na_sales) - SUM(eu_sales)) / SUM(global_sales) * 100, 2) AS na_eu_share_gap_pct,
    -- Global Baseline Reference (from Query 1.1)
    ROUND(SUM(global_sales) / COUNT(DISTINCT name), 2)                  AS market_baseline_per_game
FROM vgsales_clean;

-- Result:
-- total_na_sales       : 4392.68M  (49.24%)
-- total_eu_sales       : 2434.12M  (27.29%)
-- total_jp_sales       : 1290.95M  (14.47%)
-- total_other_sales    : 797.73M   (8.94%)
-- total_global_sales   : 8920.07M
-- na_eu_volume_gap     : 1958.56M
-- na_eu_share_gap_pct  : 21.96%
-- market_baseline      : 0.78M
--
-- Note: Regional columns do not perfectly sum to global_sales.
-- Known VGChartz methodology quirk, that global figures were sometimes independently estimated. Not a data error.


-- ============================================================

-- Query 1.3 — Industry Trend by Year (Volume + Value)
-- Scope: NULL years excluded (time-based trend query)
-- Tracks games released and total sales per year to identify industry growth phases, peak years, and saturation signals.
SELECT
    year,
    -- Volume Trend
    COUNT(*)                                                        AS games_released,
    -- Value Trend
    ROUND(SUM(global_sales), 2)                                     AS total_global_sales,
    -- Efficiency Metric
    -- Used to distinguish quality-driven vs volume-driven growth.
    ROUND(SUM(global_sales) / COUNT(*), 2)                          AS avg_sales_per_game,
    -- Market Share Contribution
    ROUND(
        SUM(global_sales) / (SELECT SUM(global_sales) FROM vgsales_clean) * 100,
        2
    )                                                               AS pct_of_total_market_sales
FROM vgsales_clean
WHERE year IS NOT NULL
GROUP BY year
ORDER BY year ASC;

-- Key findings:
-- Peak global sales : 2008 (678.90M)
-- Peak games volume : 2009 (1,431 titles) — 1-year pipeline lag after 2008 peak
-- 1995→1996 : +20% volume but +126% sales — N64/PS1 platform quality shift
-- 2001→2002 : +72% volume but +19% sales — market saturation, avg dropped 0.69→0.48M
-- 2016 appears artificially low (344 games, 0.80%) — VGChartz data collection lag, lifetime sales for 2016 titles still accumulating at time of dataset compilation


-- ============================================================

-- Query 1.4 — 1989 Tetris Skew Verification (Supporting)
-- Scope: NULL years excluded (year-specific query)
-- Confirms that the 1989 avg_sales_per_game spike (4.32M) is driven by a single Tetris (GB) bundle effect, not market trend.

-- Step 1: Confirm Tetris entries in 1989
SELECT name, platform, global_sales
FROM vgsales_clean
WHERE year = 1989
  AND LOWER(name) LIKE '%tetris%';
-- Result: 1 row — Tetris (GB) 30.26M

-- Step 2: Adjusted average excluding Tetris
SELECT
    year,
    COUNT(*)                                               AS games_released,
    ROUND(SUM(global_sales), 2)                            AS adjusted_total_sales,
    ROUND(SUM(global_sales) / COUNT(*), 2)                 AS adjusted_avg_sales_per_game
FROM vgsales_clean
WHERE year = 1989
  AND LOWER(name) NOT LIKE '%tetris%'
GROUP BY year;
-- Result: adjusted_avg_sales_per_game = 2.70M
-- Conclusion: 1989 spike is Tetris bundle effect, not a market trend.
--             Unadjusted: 4.32M | Adjusted: 2.70M


-- ============================================================
-- END OF CHAPTER 1
-- ============================================================


-- ============================================================
-- CHAPTER 2: PLATFORM WARS
-- ============================================================
-- Objective: Identify which platforms dominated the industry, when they rose and fell, and which were most commercially efficient. Includes platform lifespan, peak year analysis, era dominance, and multi-platform release behaviour.
-- ============================================================


-- Query 2.1 — Platform Sales & Efficiency Overview
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Ranks platforms by total global sales and efficiency.
-- n >= 30 filter applied to exclude platforms with insufficient
-- data coverage (Central Limit Theorem threshold).
-- Note: avg_sales_per_record = avg per platform entry, not per unique IP. Multi-platform titles appear as separate records.
SELECT 
    platform,
    -- Total Global Sales per Platform
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    -- Game Count (Records vs Unique Titles)
    -- total_game_records includes multi-platform duplicates.
    -- unique_game_titles counts distinct IPs on this platform.
    COUNT(*)                                                            AS total_game_records,
    COUNT(DISTINCT name)                                                AS unique_game_titles,
    -- Efficiency Metric
    ROUND(AVG(global_sales), 2)                                         AS avg_sales_per_record,
    -- Market Share
    ROUND(
        (SUM(global_sales) / (SELECT SUM(global_sales) FROM vgsales_clean)) * 100,
        2
    )                                                                   AS global_market_share_pct
FROM vgsales_clean
GROUP BY platform
HAVING COUNT(*) >= 30
ORDER BY total_global_sales DESC;

-- Key findings:
-- PS2 leads total sales at 1,255.64M — ~275M ahead of 2nd place X360
-- GB (2.61M) and NES (2.56M) lead efficiency — captive audience, no competition, lean library
-- DS (0.38M) lowest efficiency despite 5th in total sales — 2,162 games, heavy shovelware
-- PS4 (0.83M) 4th in efficiency despite modern era — mobile filtered casual buyers, leaving committed spenders; rising dev costs reduced low-quality releases
-- Early platforms outperform modern platforms in avg sales — market saturation effect


-- ============================================================

-- Query 2.2 — Platform Lifespan Analysis
-- Scope: NULL years excluded (time-based query)
-- Calculates active years per platform based on first and last game release year in the dataset.
-- Note: last_year reflects last recorded release, not official discontinuation date — these may differ (e.g. DC shows 2008 but was discontinued in 2001). A platform lifecycle reference table would resolve this — flagged as future expansion.
SELECT 
    platform,
    MIN(year)                           AS first_year,
    MAX(year)                           AS last_year,
    -- +1 inclusive: a platform active 2005-2016 = 12 years, not 11
    (MAX(year) - MIN(year) + 1)         AS years_active,
    ROUND(SUM(global_sales), 2)         AS total_sales,
    COUNT(*)                            AS game_count
FROM vgsales_clean
WHERE year IS NOT NULL
GROUP BY platform
HAVING COUNT(*) >= 30
ORDER BY years_active DESC;

-- Key findings:
-- PC longest at 32 years — open platform, never discontinued
-- PlayStation generational overlap visible: PS (1994–2003), PS2 (2000–2011), PS3 (2006–2016)
--   Sony deliberately kept older platforms alive for price-point segmentation
-- PS4/XOne show only 4 years — data cutoff artifact, not real lifespan
-- DS amended: 'Strongest Tokyo University Shogi DS' had erroneous Year=1985
--   (impossible — DS launched 2004). Year set to NULL during EDA. See cleaning script.


-- ============================================================

-- Query 2.3 — Platform Peak Year
-- Scope: NULL years excluded (time-based query)
-- Finds each platform's single best sales year and quantifies what percentage of lifetime sales occurred in that peak year.
-- High pct = boom-dependent platform. Low pct = steady performer.
WITH platform_yearly AS (
    -- Step 1: Aggregate sales by platform and year
    SELECT platform, year,
           SUM(global_sales) AS yearly_sales
    FROM vgsales_clean
    WHERE year IS NOT NULL
    GROUP BY platform, year
),
ranked AS (
    -- Step 2: Rank years within each platform by total sales
    SELECT platform, year AS peak_year, yearly_sales,
           RANK() OVER (PARTITION BY platform ORDER BY yearly_sales DESC) AS sales_rank
    FROM platform_yearly
),
game_counts AS (
    -- Step 3: Total game count per platform for the n>=30 filter
    SELECT platform, COUNT(*) AS total_platform_games
    FROM vgsales_clean
    WHERE year IS NOT NULL
    GROUP BY platform
),
total_platform_sales AS (
    -- Step 4: Total lifetime sales per platform
    SELECT platform, SUM(global_sales) AS total_platform_sales
    FROM vgsales_clean
    WHERE year IS NOT NULL
    GROUP BY platform
)
-- Step 5: Join everything, filter, and present
SELECT
    r.platform,
    r.peak_year,
    ROUND(r.yearly_sales, 2)                                           AS peak_year_sales,
    g.total_platform_games,
    ROUND((r.yearly_sales / tps.total_platform_sales) * 100, 2)        AS pct_of_lifetime_sales
FROM ranked r
JOIN game_counts g              ON r.platform = g.platform
JOIN total_platform_sales tps   ON r.platform = tps.platform
WHERE r.sales_rank = 1
  AND g.total_platform_games >= 30
ORDER BY peak_year_sales DESC;

-- Key findings:
-- PS2 peak: 2004 (211.78M, 17.17%) — most sustained performer of all platforms
-- Wii peak: 2009 (210.44M, 23.13%) — cultural moment driven by motion controls/Wii Sports
-- PS2 and Wii nearly identical peak sales via completely different strategies:
--   PS2 = volume (2,127 games) | Wii = mass market casual appeal
-- GB peak 1989 (64.98M) — heavily skewed by Tetris bundle effect (30.26M alone)
-- PC lowest pct at 13.82% — 32-year platform, sales spread evenly across decades
-- 2600 at 41.32% — Atari boom concentrated pre-1983 crash, real boom-bust story
-- PS4/XOne high pct — data cutoff artifact (only 4 years of data), not over-interpret


-- ============================================================

-- Query 2.4 — Era Dominance
-- Scope: NULL years excluded (time-based query)
-- Manually assigns console generation eras via CASE statement and compares total sales, volume, and efficiency across eras.
-- Note: Era boundaries are analyst-defined, not an industry standard field in the dataset. Documented for transparency.
WITH era_categorisation AS (
    SELECT
        platform,
        global_sales,
        CASE
            WHEN year BETWEEN 1980 AND 1986 THEN 'Early Gaming (1980-1986)'
            WHEN year BETWEEN 1987 AND 1993 THEN '8/16-bit Era (1987-1993)'
            WHEN year BETWEEN 1994 AND 1999 THEN '32/64-bit Era (1994-1999)'
            WHEN year BETWEEN 2000 AND 2005 THEN '6th Generation (2000-2005)'
            WHEN year BETWEEN 2006 AND 2010 THEN '7th Generation (2006-2010)'
            WHEN year BETWEEN 2011 AND 2016 THEN '8th Generation (2011-2016)'
            ELSE 'Other/Post-2016'
        END AS gaming_era
    FROM vgsales_clean
    WHERE year IS NOT NULL
      -- Apply n>=30 platform filter to exclude low-coverage platforms
      AND platform IN (
          SELECT platform FROM vgsales_clean
          GROUP BY platform HAVING COUNT(*) >= 30
      )
)
SELECT
    gaming_era,
    COUNT(*)                            AS total_games_released,
    ROUND(SUM(global_sales), 2)         AS total_era_sales,
    ROUND(AVG(global_sales), 2)         AS avg_sales_per_game
FROM era_categorisation
GROUP BY gaming_era
-- Custom chronological sort — alphabetical ORDER BY would give wrong sequence
ORDER BY
    CASE gaming_era
        WHEN 'Early Gaming (1980-1986)'     THEN 1
        WHEN '8/16-bit Era (1987-1993)'     THEN 2
        WHEN '32/64-bit Era (1994-1999)'    THEN 3
        WHEN '6th Generation (2000-2005)'   THEN 4
        WHEN '7th Generation (2006-2010)'   THEN 5
        WHEN '8th Generation (2011-2016)'   THEN 6
        ELSE 7
    END ASC;

-- Key findings:
-- Avg sales collapses as volume explodes: Early Gaming 1.50M → 6th Gen 0.52M
-- 8/16-bit era highest avg (1.72M) — NES/SNES/GB captive audience, lean quality library
-- 7th generation peak total sales (3,079M) — Wii + X360 + PS3 + DS all peaking simultaneously
-- Avg stabilises at ~0.49M from 6th gen onwards — rising dev costs filtered low-quality titles,
--   mobile absorbed casual buyers, leaving committed console spenders and established franchises
-- 8th gen lower than 7th — partly real decline, partly data cutoff for PS4/XOne


-- ============================================================

-- Query 2.5 — Launch Leader (First Release Platform)
-- Scope: NULL years excluded (multi-platform release analysis)
-- Identifies which platform received the most first releases among multi-platform titles, and each platform's launch rate relative to its total library size.
-- Co-launches (same game, same year, multiple platforms) counted for all platforms — consistent with industry simultaneous release strategy. Year-level data only — exact date granularity unavailable in this dataset; flagged as future expansion.
WITH multi_platform_games AS (
    -- Step 1: Find games that appear on more than one platform
    SELECT name
    FROM vgsales_clean
    WHERE year IS NOT NULL
    GROUP BY name
    HAVING COUNT(DISTINCT platform) > 1
),
first_release_year AS (
    -- Step 2: For each multi-platform game, find its launch year
    SELECT name, MIN(year) AS launch_year
    FROM vgsales_clean
    WHERE name IN (SELECT name FROM multi_platform_games)
    GROUP BY name
),
launch_platforms AS (
    -- Step 3: Find all platforms that had the game in its launch year
    -- Both platforms credited for same-year co-launches
    SELECT v.name, v.platform, v.year
    FROM vgsales_clean v
    INNER JOIN first_release_year fry
        ON v.name = fry.name AND v.year = fry.launch_year
),
game_counts AS (
    -- Helper: total game count per platform for n>=30 filter
    SELECT platform, COUNT(*) AS total_platform_games
    FROM vgsales_clean
    GROUP BY platform
)
-- Step 4: Count launch credits per platform and calculate launch rate
SELECT
    lp.platform,
    COUNT(*)                                                                AS launch_leader_count,
    gc.total_platform_games,
    ROUND((CAST(COUNT(*) AS DECIMAL) / gc.total_platform_games) * 100, 2)   AS launch_success_rate
FROM launch_platforms lp
JOIN game_counts gc ON lp.platform = gc.platform
WHERE gc.total_platform_games >= 30
GROUP BY lp.platform, gc.total_platform_games
ORDER BY launch_leader_count DESC;

-- Key findings:
-- PS2 leads raw launch count (962) but Xbox platforms lead launch rate:
--   XOne 75.12% | X360 73.99% | PS3 71.91%
-- Xbox launch rate dominance explained by Western publisher priority —
--   NA = 49% of global market, Xbox is NA-dominant platform
--   Western publishers (EA, Activision, Ubisoft) treat Xbox as day-one priority
-- DS lowest launch rate among major platforms (21.69%) despite 2nd largest library —
--   DS was primarily a port destination, not an original launch platform
-- GB lowest overall (8.16%) — older platform, most titles were arcade/NES ports


-- ============================================================

-- Query 2.6 — Late Port Value
-- Scope: NULL years excluded (multi-platform release analysis)
-- Compares average sales between original launch releases and late ports of the same multi-platform titles.
WITH multi_platform_games AS (
    -- Step 1: Find games that appear on more than one platform
    SELECT name
    FROM vgsales_clean
    WHERE year IS NOT NULL
    GROUP BY name
    HAVING COUNT(DISTINCT platform) > 1
),
first_release_year AS (
    -- Step 2: For each multi-platform game, find its launch year
    SELECT name, MIN(year) AS launch_year
    FROM vgsales_clean
    WHERE name IN (SELECT name FROM multi_platform_games)
    GROUP BY name
),
release_categorized AS (
    -- Step 3: Flag every record as 'Launch' or 'Late Port'
    -- Launch = game released in its first recorded year on any platform
    -- Late Port = same game released in a subsequent year on a different platform
    SELECT
        v.name,
        v.platform,
        v.global_sales,
        CASE
            WHEN v.year = fry.launch_year THEN 'Launch'
            ELSE 'Late Port'
        END AS release_type
    FROM vgsales_clean v
    INNER JOIN first_release_year fry ON v.name = fry.name
)
-- Step 4: Compare avg sales between launch and late port releases
SELECT
    release_type,
    COUNT(*)                            AS total_records,
    ROUND(SUM(global_sales), 2)         AS total_sales_volume,
    ROUND(AVG(global_sales), 2)         AS avg_sales_per_game
FROM release_categorized
GROUP BY release_type;

-- Key findings:
-- Launch avg: 0.61M | Late Port avg: 0.51M — 16% sales penalty for late ports
-- Gap smaller than expected — some ports arrive on larger install base platforms, price drops drive volume, some include extra content (GOTY editions)
-- Sample note: 6,747 launch records vs 993 port records — uneven but sufficient
-- Genre-level port penalty varies — RPGs port well, sports games port poorly
--   (explored further in Chapter 4)


-- ============================================================

-- Query 2.7 — Best Selling Game Per Platform
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Identifies the single best selling game on each platform and quantifies its dominance as a % of platform lifetime sales.
-- Surfaces the hardware bundle effect (Tetris/GB, Wii Sports/Wii) as a recurring pattern across eras, not a one-off anomaly.
-- Note: Tetris (GB) dominates 1989 peak year (Query 2.3) but Pokemon Red/Blue edges it out for GB lifetime sales.
WITH game_platform_sales AS (
    -- Step 1: Total sales per game per platform
    SELECT
        platform,
        name,
        SUM(global_sales) AS total_sales
    FROM vgsales_clean
    GROUP BY platform, name
),
ranked AS (
    -- Step 2: Rank games within each platform by total sales
    SELECT
        platform,
        name,
        total_sales,
        RANK() OVER (PARTITION BY platform ORDER BY total_sales DESC) AS sales_rank
    FROM game_platform_sales
),
platform_totals AS (
    -- Step 3: Total lifetime sales per platform for dominance % calculation
    SELECT platform, SUM(global_sales) AS platform_total_sales
    FROM vgsales_clean
    GROUP BY platform
)
-- Step 4: Join, filter to top game per platform, calculate dominance %
SELECT
    r.platform,
    r.name                                                              AS best_selling_game,
    ROUND(r.total_sales, 2)                                             AS game_sales,
    ROUND(pt.platform_total_sales, 2)                                   AS platform_total_sales,
    ROUND((r.total_sales / pt.platform_total_sales) * 100, 2)           AS pct_of_platform_sales
FROM ranked r
JOIN platform_totals pt ON r.platform = pt.platform
WHERE r.sales_rank = 1
  AND pt.platform_total_sales >= (
      SELECT MIN(platform_total) FROM (
          SELECT SUM(global_sales) AS platform_total
          FROM vgsales_clean
          GROUP BY platform
          HAVING COUNT(*) >= 30
      ) t
  )
ORDER BY pct_of_platform_sales DESC;

-- Key findings:
-- GEN: Sonic the Hedgehog 2 = 21.26% of platform — one game dominates a thin library
-- NES: Super Mario Bros = 16.03% — NES was essentially a Mario delivery platform early on
-- GB: Pokemon Red/Blue = 12.28% lifetime best seller (Tetris dominates 1989 peak year only)
-- Wii: Wii Sports = 8.93% — bundle effect confirmed but less dominant than early era titles
-- PS2: GTA San Andreas = only 1.66% — 2,161 game library prevents any single title dominating
-- Pattern: early platforms show high single-game dominance; modern platforms spread sales across massive libraries — market saturation story confirmed from a new angle

-- ============================================================
-- END OF CHAPTER 2
-- ============================================================


-- ============================================================
-- CHAPTER 3: PUBLISHER POWER
-- ============================================================
-- Objective: Identify which publishers dominate the market, how concentrated the industry is, and which publishers are most commercially efficient per game released.
-- ============================================================


-- Query 3.1 — Publisher Sales Overview
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Ranks publishers by total global sales with regional breakdown.
-- n >= 30 filter applied for statistical reliability.
-- Note: 'Unknown' (0.39%) and 'N/A' (0.17%) are two separate catch-all entries in VGChartz, both retained in dataset but excluded from publisher-level narrative conclusions.
SELECT 
    publisher,
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    COUNT(*)                                                            AS total_game_records,
    COUNT(DISTINCT name)                                                AS unique_game_titles,
    ROUND(AVG(global_sales), 2)                                         AS avg_sales_per_record,
    ROUND(
        (SUM(global_sales) / (SELECT SUM(global_sales) FROM vgsales_clean)) * 100,
        2
    )                                                                   AS global_market_share_pct,
    -- Regional Breakdown
    -- Included to support East vs West publisher analysis in Chapter 5
    ROUND(SUM(na_sales), 2)                                             AS total_na_sales,
    ROUND(SUM(eu_sales), 2)                                             AS total_eu_sales,
    ROUND(SUM(jp_sales), 2)                                             AS total_jp_sales,
    ROUND(SUM(other_sales), 2)                                          AS total_other_sales,
    ROUND(SUM(na_sales) / SUM(global_sales) * 100, 2)                   AS na_share_pct,
    ROUND(SUM(eu_sales) / SUM(global_sales) * 100, 2)                   AS eu_share_pct,
    ROUND(SUM(jp_sales) / SUM(global_sales) * 100, 2)                   AS jp_share_pct
FROM vgsales_clean
GROUP BY publisher
HAVING COUNT(*) >= 30
ORDER BY total_global_sales DESC;

-- Key findings:
-- Nintendo leads at 1,786M total sales AND 2.54M avg — dominant on both volume and efficiency
-- EA (1,110M) and Activision (727M) are the Western publisher giants — both heavily NA-focused
-- East vs West divide clearly visible in JP share:
--   EA: 1.26% JP | Activision: 0.90% JP | Namco Bandai: 50.01% JP | Banpresto: 94.48% JP
-- 'Unknown' and 'N/A' are separate VGChartz catch-all entries — combined ~0.56% of market


-- ============================================================

-- Query 3.2 — Market Concentration Analysis
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Quantifies what share of the total market the top N publishers control — tests the market concentration / oligopoly hypothesis.
-- Main query uses top 10; supporting checks run for top 5 and 20.
WITH RankedPublishers AS (
    SELECT
        publisher,
        SUM(global_sales)                                               AS publisher_global_sales,
        ROUND(
            (SUM(global_sales) / (SELECT SUM(global_sales) FROM vgsales_clean)) * 100,
            2
        )                                                               AS individual_market_share_pct,
        ROW_NUMBER() OVER (ORDER BY SUM(global_sales) DESC)             AS publisher_rank
    FROM vgsales_clean
    GROUP BY publisher
)
SELECT
    COUNT(*)                                    AS publishers_included,
    ROUND(SUM(publisher_global_sales), 2)       AS combined_sales,
    ROUND(SUM(individual_market_share_pct), 2)  AS combined_market_share_pct,
    ROUND(AVG(publisher_global_sales), 2)       AS avg_sales_per_publisher,
    ROUND(MAX(individual_market_share_pct), 2)  AS dominant_leader_share_pct
FROM RankedPublishers
WHERE publisher_rank <= 10;

-- Key findings (all three cuts):
-- Top 5  publishers : 52.77% of market (4,706M) — majority controlled by 5 companies
-- Top 10 publishers : 70.16% of market (6,257M) — textbook oligopoly
-- Top 20 publishers : 85.42% of market (7,618M) — 20 of 579 publishers = 85% of sales
-- Remaining 559 publishers share only ~14.58% of total market
-- Nintendo alone = 20.03% — nearly a third of all top 10 publisher sales
-- More extreme than the 80/20 rule — closer to 85/3.5 rule


-- ============================================================

-- Query 3.3 — Publisher Efficiency Ranking
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Ranks publishers by avg sales per game to identify quality-over-quantity publishers. 
-- Dual filter applied: n >= 30 games AND total sales >= 100M. This catches both the "too few games" problem and the "many obscure games" problem simultaneously.
SELECT
    publisher,
    ROUND(AVG(global_sales), 2)                                         AS avg_sales_per_record,
    COUNT(*)                                                            AS total_game_records,
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    ROUND(AVG(na_sales), 2)                                             AS avg_na_sales_per_game,
    ROUND(AVG(eu_sales), 2)                                             AS avg_eu_sales_per_game,
    ROUND(AVG(jp_sales), 2)                                             AS avg_jp_sales_per_game,
    COUNT(DISTINCT name)                                                AS unique_game_titles
FROM vgsales_clean
GROUP BY publisher
HAVING COUNT(*) >= 30
   AND SUM(global_sales) >= 100.0
ORDER BY avg_sales_per_record DESC;

-- Key findings:
-- Nintendo (2.54M) leads efficiency by wide margin — 3x Sony SCE (0.89M) in 2nd place
-- Nintendo controls both hardware and software — captive audience effect at publisher level
-- Microsoft Game Studios (1.30M, 189 games) — small focused portfolio of tentpole franchises
--   (Halo, Forza, Gears of War) — quality over quantity strategy
-- Warner Bros. (0.66M, 73 unique titles) — licensed IP (Batman, LEGO, Harry Potter)
--   drives reliable sales on brand recognition alone
-- Namco Bandai (0.27M, 932 games) and Konami (0.34M, 832 games) — volume strategies
--   with far lower per-game efficiency than Nintendo despite larger libraries
-- JP avg column: Nintendo 0.65M | EA 0.01M — home market strength vs Western absence


-- ============================================================
-- END OF CHAPTER 3
-- ============================================================


-- ============================================================
-- CHAPTER 4: GENRE INTELLIGENCE
-- ============================================================
-- Objective: Identify which genres dominate the market, which are most efficient, and how genre preference varies by region.
-- Includes port performance analysis by genre connecting back to Chapter 2's late port findings.
-- ============================================================


-- Query 4.1 — Genre Sales Overview
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- No n >= 30 filter needed — only 12 genres, all with substantial game counts. Regional breakdown included for Chapter 5 setup.
SELECT
    genre,
    COUNT(*)                                                            AS total_game_records,
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    ROUND(AVG(global_sales), 2)                                         AS avg_sales_per_record,
    ROUND(
        (SUM(global_sales) / (SELECT SUM(global_sales) FROM vgsales_clean)) * 100,
        2
    )                                                                   AS global_market_share_pct,
    -- Regional Breakdown
    ROUND(SUM(na_sales), 2)                                             AS total_na_sales,
    ROUND(SUM(eu_sales), 2)                                             AS total_eu_sales,
    ROUND(SUM(jp_sales), 2)                                             AS total_jp_sales,
    ROUND(SUM(other_sales), 2)                                          AS total_other_sales,
    ROUND(SUM(na_sales) / SUM(global_sales) * 100, 2)                   AS na_share_pct,
    ROUND(SUM(eu_sales) / SUM(global_sales) * 100, 2)                   AS eu_share_pct,
    ROUND(SUM(jp_sales) / SUM(global_sales) * 100, 2)                   AS jp_share_pct
FROM vgsales_clean
GROUP BY genre
ORDER BY total_global_sales DESC;

-- Key findings:
-- Action highest total sales (1,751M) but Platform highest efficiency (0.94M avg)
-- Action = broad appeal, high volume, many mediocre titles dragging avg down
-- Platform = harder to design well, fewer studios attempt it, quality bar higher
-- Shooter punches above weight: 3rd total sales, 2nd efficiency (0.79M) — above market baseline
-- Adventure worst efficiency (0.19M) — broad genre definition, many niche/obscure titles
-- Shooter NA share: 56.16% — highest NA concentration of any genre


-- ============================================================

-- Query 4.2 — Regional Genre Preference (Over/Under Index)
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Identifies genres that over or under-index in each region relative to global average. Positive index = region loves this genre more than global average. Negative = avoids it.
WITH GenreShares AS (
    SELECT
        genre,
        ROUND(
            (SUM(global_sales) / (SELECT SUM(global_sales) FROM vgsales_clean)) * 100,
            2
        )                                                               AS global_share_pct,
        ROUND(
            (SUM(na_sales) / (SELECT SUM(na_sales) FROM vgsales_clean)) * 100,
            2
        )                                                               AS na_regional_share_pct,
        ROUND(
            (SUM(eu_sales) / (SELECT SUM(eu_sales) FROM vgsales_clean)) * 100,
            2
        )                                                               AS eu_regional_share_pct,
        ROUND(
            (SUM(jp_sales) / (SELECT SUM(jp_sales) FROM vgsales_clean)) * 100,
            2
        )                                                               AS jp_regional_share_pct
    FROM vgsales_clean
    GROUP BY genre
)
SELECT
    genre,
    global_share_pct,
    na_regional_share_pct,
    eu_regional_share_pct,
    jp_regional_share_pct,
    -- Variance Index
    -- Positive = over-indexes (region loves this genre more than global average)
    -- Negative = under-indexes (region avoids this genre vs global average)
    ROUND(na_regional_share_pct - global_share_pct, 2)                 AS na_index,
    ROUND(jp_regional_share_pct - global_share_pct, 2)                 AS jp_index
FROM GenreShares
ORDER BY global_share_pct DESC;

-- Key findings:
-- Shooter: NA +1.63, JP -8.67 — largest East/West divide in the dataset
-- Role-Playing: NA -2.95, JP +16.89 — Japan's signature genre, 2.6x global average
-- Platform: NA +0.86, JP +0.81 — only genre both regions over-index on simultaneously
-- Racing: JP -3.82 — Japan under-indexes despite being home of Gran Turismo
-- NA and EU follow global averages closely — most genre preferences are Western-driven


-- ============================================================

-- Query 4.3 — Genre Port Performance
-- Scope: NULL years excluded (multi-platform release analysis)
-- Extends Chapter 2's late port finding (Query 2.6) to genre level.
-- Quantifies the port penalty or port premium for each genre.
-- Negative port_penalty_pct = late ports sell worse than launch.
-- Positive port_penalty_pct = late ports outperform launch releases.
WITH multi_platform_games AS (
    -- Step 1: Isolate games that appear on more than one platform
    SELECT name
    FROM vgsales_clean
    WHERE year IS NOT NULL
    GROUP BY name
    HAVING COUNT(DISTINCT platform) > 1
),
first_release_year AS (
    -- Step 2: Extract the absolute launch year for each multi-platform title
    SELECT name, MIN(year) AS launch_year
    FROM vgsales_clean
    WHERE name IN (SELECT name FROM multi_platform_games)
    GROUP BY name
),
release_categorized AS (
    -- Step 3: Map records to launch years, keeping genre intact
    SELECT
        v.name,
        v.genre,
        v.platform,
        v.global_sales,
        CASE
            WHEN v.year = fry.launch_year THEN 'Launch'
            ELSE 'Late Port'
        END AS release_type
    FROM vgsales_clean v
    INNER JOIN first_release_year fry ON v.name = fry.name
)
-- Step 4: Calculate genre-specific averages and port penalty
SELECT
    genre,
    COUNT(CASE WHEN release_type = 'Launch' THEN 1 END)                         AS launch_records,
    COUNT(CASE WHEN release_type = 'Late Port' THEN 1 END)                      AS late_port_records,
    ROUND(AVG(CASE WHEN release_type = 'Launch' THEN global_sales END), 2)      AS avg_launch_sales,
    ROUND(AVG(CASE WHEN release_type = 'Late Port' THEN global_sales END), 2)   AS avg_late_port_sales,
    -- Absolute difference
    ROUND(
        AVG(CASE WHEN release_type = 'Late Port' THEN global_sales END) -
        AVG(CASE WHEN release_type = 'Launch' THEN global_sales END),
        2
    )                                                                           AS absolute_port_penalty,
    -- Percentage difference
    -- Negative = late ports sell worse | Positive = late ports outperform
    ROUND(
        (
            (AVG(CASE WHEN release_type = 'Late Port' THEN global_sales END) -
             AVG(CASE WHEN release_type = 'Launch' THEN global_sales END)) /
            AVG(CASE WHEN release_type = 'Launch' THEN global_sales END)
        ) * 100,
        2
    )                                                                           AS port_penalty_pct
FROM release_categorized
GROUP BY genre
ORDER BY port_penalty_pct ASC;

-- Key findings:
-- Shooter: -56.91% — steepest port penalty, hype/community driven, day-one genre
-- Adventure: -56.31% — linear gameplay, story already known by port release
-- Fighting: -49.15% — competitive community already established on launch platform
-- Puzzle: +292.76% — largest port premium, patient casual buyers find it on new platforms
--   NOTE: small sample (118 launch, 27 port records) — interpret with caution
-- Platform: +46.51% — ports find new audiences, evergreen gameplay holds up well
-- Sports: -5.01% — surprisingly resilient for a time-sensitive genre
-- Overall pattern: story/hype-driven genres port poorly, casual/evergreen genres port well


-- ============================================================
-- END OF CHAPTER 4
-- ============================================================


-- ============================================================
-- CHAPTER 5: REGIONAL BEHAVIOUR
-- ============================================================
-- Objective: Explore how sales and publisher strategies differ across regions. Tests the hypothesis that Japanese publishers depend on export markets for commercial survival, and quantifies the East vs West publisher divide established in Chapter 3.
-- ============================================================


-- Query 5.1 — Publisher Home Market Dependency
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Assigns each major publisher a home region via CASE statement and calculates what percentage of their sales come from home.
-- Dual filter: n >= 30 AND total sales >= 100M (Tier 1 publishers only)
-- Home region assignments based on publisher headquarters:
--   Japan  : Nintendo, Sony SCE, Square Enix, Capcom, Sega, Konami, Namco Bandai
--   Europe : Ubisoft
--   NA     : All remaining Tier 1 publishers
WITH PublisherOrigins AS (
    SELECT 
        publisher,
        SUM(global_sales) AS total_global_sales,
        SUM(na_sales)     AS total_na_sales,
        SUM(eu_sales)     AS total_eu_sales,
        SUM(jp_sales)     AS total_jp_sales,
        CASE 
            WHEN publisher IN (
                'Nintendo', 'Sony Computer Entertainment', 'Square Enix', 
                'Capcom', 'Sega', 'Konami Digital Entertainment', 'Namco Bandai Games'
            ) THEN 'Japan'
            WHEN publisher IN ('Ubisoft') THEN 'Europe'
            ELSE 'North America'
        END AS home_region
    FROM vgsales_clean
    GROUP BY publisher
    HAVING COUNT(*) >= 30 
       AND SUM(global_sales) >= 100.0
)
SELECT 
    publisher,
    home_region,
    ROUND(total_global_sales, 2)                                        AS total_global_sales,
    -- Home sales volume based on assigned region
    ROUND(
        CASE 
            WHEN home_region = 'Japan'  THEN total_jp_sales
            WHEN home_region = 'Europe' THEN total_eu_sales
            ELSE total_na_sales
        END, 2
    )                                                                   AS primary_home_sales,
    -- Home dependency index
    ROUND(
        (CASE 
            WHEN home_region = 'Japan'  THEN total_jp_sales
            WHEN home_region = 'Europe' THEN total_eu_sales
            ELSE total_na_sales
        END / total_global_sales) * 100, 2
    )                                                                   AS home_dependency_share_pct
FROM PublisherOrigins
ORDER BY home_dependency_share_pct DESC;

-- Key findings:
-- NA publishers are more home-dependent: Atari 69.99%, Microsoft 63.20%, Activision 59.07%
-- Japanese publishers are export-dependent despite creating the industry:
--   Namco Bandai 50.01% | Konami 32.19% | Capcom 33.89% | Nintendo 25.49% | Sony SCE 12.20%
-- Nintendo most globally balanced (25.49% JP) — universal game design transcends regional taste
-- Sony SCE least home-dependent of all publishers (12.20%) — PlayStation is structurally
--   a Western market product despite Japanese origins


-- ============================================================

-- Query 5.2 — Japanese Publisher Domestic vs Export Breakdown
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Isolates the 7 major Japanese publishers and quantifies exactly
-- how much revenue comes from domestic (JP) vs Western export markets.
SELECT 
    publisher,
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    -- Absolute Regional Volumes
    ROUND(SUM(jp_sales), 2)                                             AS total_jp_sales,
    ROUND(SUM(na_sales), 2)                                             AS total_na_sales,
    ROUND(SUM(eu_sales), 2)                                             AS total_eu_sales,
    ROUND(SUM(other_sales), 2)                                          AS total_other_sales,
    -- Domestic vs Export Share Matrix
    ROUND(SUM(jp_sales) / SUM(global_sales) * 100, 2)                   AS domestic_jp_share_pct,
    ROUND(SUM(na_sales) / SUM(global_sales) * 100, 2)                   AS export_na_share_pct,
    ROUND(SUM(eu_sales) / SUM(global_sales) * 100, 2)                   AS export_eu_share_pct,
    -- Combined Western Footprint (NA + EU)
    ROUND((SUM(na_sales) + SUM(eu_sales)) / SUM(global_sales) * 100, 2) AS combined_western_share_pct
FROM vgsales_clean
WHERE publisher IN (
    'Nintendo', 'Sony Computer Entertainment', 'Square Enix', 
    'Capcom', 'Sega', 'Konami Digital Entertainment', 'Namco Bandai Games'
)
GROUP BY publisher
HAVING COUNT(*) >= 30 
   AND SUM(global_sales) >= 100.0
ORDER BY combined_western_share_pct DESC;

-- Key findings:
-- Every Japanese publisher earns more from Western markets than from Japan
-- Sony SCE most export-dependent: 12.20% JP vs 74.56% Western
-- Namco Bandai only exception where domestic (50%) approaches Western (44%) —
--   publishes heavily JP-oriented IP (Dragon Ball, One Piece, Gundam)
-- Nintendo 25.49% domestic, 69.16% Western — most globally balanced Japanese publisher
-- Confirms: Japan created the modern gaming industry but cannot sustain it alone


-- ============================================================

-- Query 5.3 — Western Publisher Japan Presence (Mirror Analysis)
-- Scope: All rows incl. NULL year (non-temporal aggregate)
-- Mirror of Query 5.2 — quantifies how little Western publishers
-- earn from Japan, completing the East vs West divide picture.
-- Uses NOT IN to exclude Japanese publishers cleanly.
SELECT 
    publisher,
    ROUND(SUM(global_sales), 2)                                         AS total_global_sales,
    ROUND(SUM(jp_sales), 2)                                             AS total_jp_sales,
    ROUND(SUM(na_sales), 2)                                             AS total_na_sales,
    ROUND(SUM(eu_sales), 2)                                             AS total_eu_sales,
    ROUND(SUM(other_sales), 2)                                          AS total_other_sales,
    ROUND(SUM(jp_sales) / SUM(global_sales) * 100, 2)                   AS jp_share_pct,
    ROUND(SUM(na_sales) / SUM(global_sales) * 100, 2)                   AS na_share_pct,
    ROUND(SUM(eu_sales) / SUM(global_sales) * 100, 2)                   AS eu_share_pct,
    ROUND((SUM(na_sales) + SUM(eu_sales)) / SUM(global_sales) * 100, 2) AS combined_western_share_pct
FROM vgsales_clean
WHERE publisher NOT IN (
    'Nintendo', 'Sony Computer Entertainment', 'Square Enix', 
    'Capcom', 'Sega', 'Konami Digital Entertainment', 'Namco Bandai Games'
)
GROUP BY publisher
HAVING COUNT(*) >= 30 
   AND SUM(global_sales) >= 100.0
ORDER BY combined_western_share_pct DESC;

-- Key findings:
-- Every Western publisher earns less than 2% from Japan
-- Microsoft Game Studios: 1.33% JP despite 245M total sales
-- Activision: 0.90% JP — essentially invisible in Japan
-- Average JP share across all Western Tier 1 publishers: ~1.3%
-- Average Western share across all Western Tier 1 publishers: ~88%
-- Two parallel industries sharing one global market, separated by regional taste


-- ============================================================
-- END OF CHAPTER 5
-- ============================================================


-- ============================================================
-- END OF EDA QUERIES
-- ============================================================
