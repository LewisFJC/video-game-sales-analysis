# Exploratory Data Analysis (EDA) on Video Game Sales: A Market Intelligence Study (1980–2016)

**Author:** Lewis FJC | [GitHub](https://github.com/LewisFJC) | [Portfolio](https://LewisFJC.github.io)
**Dataset:** VGChartz Video Game Sales (Gregory Smith, Kaggle)
**Tools:** MySQL | Power BI (Phase 3) | Python (Phase 3)

---

## Executive Summary

This project analyses 36 years of global video game sales data (16,592 records across 31 platforms, 579 publishers, and 12 genres) to answer the questions a publisher, platform maker, or market analyst would actually ask — where to launch, which strategy wins, and why Japan and the West operate as two largely separate industries.

**Key findings at a glance:**
- North America controls 49% of the global market — understanding NA is non-negotiable for any publisher targeting commercial success
- 10 publishers out of 579 control 70% of total sales — the industry is a textbook oligopoly dominated by Nintendo, EA, and Activision
- Japanese publishers earn more from Western markets than from Japan — every major Japanese publisher is structurally export-dependent
- Early platforms averaged 1.72M sales per game vs 0.49M in the modern era — market saturation, not quality decline, explains the drop
- Late Shooter ports suffer a 56.9% sales penalty — genre determines whether porting is commercially viable

---

## Business Problem

The global video game industry generated over 8.9 billion units in sales between 1980 and 2016. For publishers deciding where to launch, which genre to invest in, or which platform to prioritise — the right data-driven answer can mean the difference between a blockbuster and a flop.

This analysis approaches the dataset as a market intelligence exercise:
- Which platforms and eras generated the most commercial value?
- Which publishers dominate, and what strategies drive their efficiency?
- How do regional taste differences affect genre and platform decisions?
- Do late ports make commercial sense — and for which genres?

---

## Methodology

Exploratory Data Analysis (EDA) using SQL (MySQL). Data was first cleaned and documented in a structured cleaning script (`data_cleaning.sql`), then analysed across five thematic chapters (`eda_queries.sql`).

Each query is documented with its business objective, scoping decisions, and key findings inline. Analysis approach: treat each chapter as a business question, not just an aggregation exercise — surface patterns, flag anomalies, and connect findings across chapters into a coherent market narrative.

**Scoping rule applied throughout:**
- Non-temporal queries (totals, rankings) → include NULL year rows (270 rows, 1.63% of dataset)
- Time-based queries (trends, era analysis) → exclude NULL year rows (`WHERE Year IS NOT NULL`)

---

## Skills Demonstrated

**SQL:** CTEs, Window Functions (RANK, ROW_NUMBER, LAG), Subqueries, Aggregations, CASE statements, Multi-table JOINs, HAVING filters, Conditional aggregation (CASE inside AVG/COUNT)

**Data Cleaning:** NULL handling, duplicate resolution, data type management, domain knowledge validation (detecting impossible platform/year combinations)

**Analytical Thinking:** Cross-chapter narrative building, statistical awareness (n ≥ 30 threshold, skew detection, sample size caveats), business framing of technical findings

**Documentation:** Inline query comments, README narrative, cleaning decision logging, limitation flagging

---

## Business Recommendations

Based on the analysis, if advising a mid-size publisher entering the market:

1. **Launch on Western platforms first** — NA + EU = 76.5% of global sales. Xbox platforms have the highest launch rates among Western publishers for a reason — NA is the single largest market and Xbox is NA-dominant.
2. **Invest in Platform or Shooter genres** — both outperform the 0.78M market baseline. Avoid Adventure (0.19M avg) unless targeting a niche audience.
3. **Don't port Shooters late** — 56.9% sales penalty for late Shooter ports. If you can't launch day-one on a platform, reconsider the port entirely for this genre.
4. **Study Nintendo's global balance** — the only publisher with genuinely balanced regional sales (NA 45.7%, EU 23.4%, JP 25.5%). Universal design and language-agnostic gameplay is a deliberate strategy, not an accident.
5. **Japan requires a dedicated strategy** — Western publishers average only 1.3% JP sales. If Japan is a target market, treat it as a separate product decision, not an afterthought.

---

## Project Structure

| File | Description |
|---|---|
| `data_cleaning.sql` | Full data cleaning script with all decisions documented |
| `eda_queries.sql` | All 15 EDA queries organised by chapter with inline findings |
| `README.md` | This file — narrative, findings, recommendations, and limitations |
| `/results/` | CSV exports of all query results for Phase 3 visualisation |

---

## Data Cleaning Summary

- Source: `vgsales.csv` — 16,598 raw rows
- Year column loaded as TEXT to handle 'N/A' strings, then converted to INT after cleaning
- 'N/A' year values converted to NULL (270 rows, 1.63% of dataset)
- 2 duplicates removed: Madden NFL 13 (PS3) rank 16130, Wii de Asobu: Metroid Prime rank 15002
- 4 post-2016 rows excluded (sparse, incomplete coverage)
- Final analysis table `vgsales_clean`: 16,592 rows, 1980–2016
- NULL year rows retained for non-temporal queries; excluded for time-based trend analysis
- 'Unknown' publisher (0.39%) and 'N/A' publisher (0.17%) retained in dataset — excluded from publisher-level narrative conclusions
- Late amendment: 'Strongest Tokyo University Shogi DS' had erroneous Year = 1985 (impossible — DS launched 2004). Detected during EDA, Year set to NULL.
- Normalisation considered and deliberately skipped — the dataset is a historical flat file with no update requirements. This decision is consistent with how analytical flat files are handled in real-world data pipelines.

---

## Chapter 1 — Market Overview

### Scope
- Coverage: 1980–2016 | 16,592 records | 11,490 unique titles
- Platforms: 31 | Publishers: 579 (incl. 'Unknown' and 'N/A' catch-alls) | Genres: 12

---

### 1.1 Total Market Size

| Metric | Value |
|---|---|
| Total Global Sales | 8,920.07M units |
| Total NA Sales | 4,392.68M units |
| Total EU Sales | 2,434.12M units |
| Total JP Sales | 1,290.95M units |
| Total Other Sales | 797.73M units |
| Avg Sales per Unique Game | 0.78M units |

> **Market baseline: 0.78M units per unique game.** Used as benchmark throughout subsequent chapters — any genre, platform, or publisher averaging above this is outperforming the market.

---

### 1.2 Regional Market Share

| Region | Sales (M) | Market Share |
|---|---|---|
| North America | 4,392.68 | 49.24% |
| Europe | 2,434.12 | 27.29% |
| Japan | 1,290.95 | 14.47% |
| Other | 797.73 | 8.94% |

**Key findings:**
- NA alone accounts for nearly half the global market.
- The Western market (NA + EU combined) controls 76.53% of all units sold.
- NA outsells EU by 1,958.56M units — a 21.96 percentage point gap.
- Japan, despite being the birthplace of the modern gaming industry, accounts for only 14.47% of global sales — raising the question of whether Japanese publishers depend on export markets for commercial success. *(Resolved in Chapter 5.)*
- 'Other' region (8.94%) covers Australia, Latin America, Middle East, and Southeast Asia — tracked legitimate sales only, not granular enough for regional breakdown.
- Note: Regional columns do not perfectly sum to Global_Sales — a known VGChartz methodology quirk where global figures were sometimes independently estimated. Not a data error.

<!-- Chart: Regional Sales Breakdown (pie or bar) — to be added in Phase 3 -->

---

### 1.3 Industry Trend — Sales & Volume by Year

| Highlight | Year | Value |
|---|---|---|
| Peak global sales | 2008 | 678.90M units |
| Peak games released | 2009 | 1,431 titles |
| Highest avg sales/game (unadjusted) | 1989 | 4.32M |
| Highest avg sales/game (adjusted) | 1989 | 2.70M (excl. Tetris GB bundle) |

**Key findings:**
- Peak sales (2008) and peak volume (2009) are one year apart — consistent with a pipeline lag effect. Publishers greenlit projects during the 2008 boom; those games shipped in 2009 after the market had already begun softening.
- 1995 → 1996: Games released grew ~20% but sales nearly doubled (+126%). Driven by the Nintendo 64 launch and PlayStation momentum — a platform quality shift, not a volume shift. *(Explored further in Chapter 2.)*
- 2001 → 2002: Games released grew ~72% but sales grew only 19%. Average sales per game dropped from 0.69M to 0.48M — a classic market saturation signal.
- 1989 shows the highest avg_sales_per_game at 4.32M, but this is heavily skewed by Tetris (30.26M global sales, Game Boy hardware bundle effect). Excluding Tetris, the adjusted average is 2.70M.
- 2016 data appears artificially low (344 games, 0.80% market share) due to VGChartz data collection lag — lifetime sales for 2016 titles were still accumulating when this dataset was compiled. This is not a real market collapse.

<!-- Chart: Dual-axis line chart — games_released + total_global_sales by year — to be added in Phase 3 -->

---

## Chapter 2 — Platform Wars

### Scope
- n ≥ 30 platform filter applied throughout for statistical reliability
- Manufacturer/family grouping not possible from this dataset alone — flagged as limitation
- Era boundaries manually defined via CASE statement — analyst-defined, not a dataset field

---

### 2.1 Platform Sales & Efficiency Overview

| Platform | Total Sales (M) | Games | Avg Sales/Game |
|---|---|---|---|
| PS2 | 1,255.64 | 2,161 | 0.58M |
| X360 | 979.96 | 1,265 | 0.77M |
| PS3 | 957.83 | 1,328 | 0.72M |
| Wii | 926.69 | 1,324 | 0.70M |
| DS | 822.20 | 2,162 | 0.38M |
| GB | 255.45 | 98 | 2.61M |
| NES | 251.07 | 98 | 2.56M |

**Key findings:**
- PS2 dominates total sales at 1,255M — ~275M ahead of second place X360.
- GB (2.61M) and NES (2.56M) lead efficiency despite small libraries — captive audience, no competition, lean but quality catalogues. Both well above the 0.78M market baseline.
- DS ranks 5th in total sales but last in efficiency (0.38M) — 2,162 games, heavily diluted by shovelware.
- PS4 (0.83M) ranks 4th in efficiency despite being a modern platform — mobile gaming filtered casual buyers, rising dev costs reduced low-quality releases.
- Early platforms consistently outperform modern platforms in avg sales — confirms the market saturation effects first identified in Chapter 1.

---

### 2.2 Platform Lifespan

**Key findings:**
- PC longest active at 32 years — open platform, never discontinued.
- PlayStation generational overlap visible: PS (1994–2003), PS2 (2000–2011), PS3 (2006–2016). Sony deliberately kept older platforms alive to capture different price-point buyers simultaneously.
- PS4 and XOne show only 4 years of data — data cutoff artifact, not real lifespan.
- Note: last_year reflects the last recorded VGChartz release, not official discontinuation date — flagged as future expansion with a platform lifecycle reference table.

---

### 2.3 Platform Peak Year

| Platform | Peak Year | Peak Sales (M) | % of Lifetime Sales |
|---|---|---|---|
| PS2 | 2004 | 211.78 | 17.17% |
| Wii | 2009 | 210.44 | 23.13% |
| X360 | 2010 | 171.05 | 17.64% |
| PS | 1998 | 169.58 | 23.31% |
| PS3 | 2011 | 159.37 | 16.79% |
| GB | 1989 | 64.98 | 25.54% |
| PC | 2011 | 35.25 | 13.82% |

**Key findings:**
- PS2 and Wii achieved nearly identical peak sales (211M vs 210M) via completely different strategies — PS2 through library volume (2,127 games), Wii through mass market casual appeal (motion controls, Wii Sports bundle).
- PS2 and PS3 are the most sustained performers (17.17% and 16.79%) — sales spread evenly across long lifecycles.
- PC lowest at 13.82% — 32-year platform with no single dominant era.
- 2600 at 41.32% — Atari boom genuinely concentrated pre-1983 crash. A real boom-bust story in one number.
- GB 1989 peak heavily skewed by Tetris bundle effect (30.26M of 64.98M peak). See Appendix — Supporting Checks.
- PS4/XOne high percentages are data cutoff artifacts — only 4 years of lifetime data available.

> **Interpretation:** High % of lifetime sales in peak year = boom-dependent platform. Low % = consistent, sustained performer.

<!-- Chart: Grouped bar — peak_year_sales vs total_lifetime_sales per platform — to be added in Phase 3 -->

---

### 2.4 Era Dominance

| Era | Games Released | Total Sales (M) | Avg Sales/Game |
|---|---|---|---|
| Early Gaming (1980–1986) | 156 | 234.15 | 1.50M |
| 8/16-bit Era (1987–1993) | 189 | 324.17 | 1.72M |
| 32/64-bit Era (1994–1999) | 1,574 | 1,064.69 | 0.68M |
| 6th Generation (2000–2005) | 4,135 | 2,164.69 | 0.52M |
| 7th Generation (2006–2010) | 6,328 | 3,078.82 | 0.49M |
| 8th Generation (2011–2016) | 3,881 | 1,920.05 | 0.49M |

**Key findings:**
- Average sales per game collapses as volume explodes — from 1.50M in the early era to 0.49M by the 6th generation.
- 8/16-bit era highest efficiency at 1.72M — NES, SNES, and GB with captive audiences and no competition.
- 7th generation (Wii + X360 + PS3 + DS) is the commercial peak at 3,079M — all major platforms peaking simultaneously.
- Average stabilises at ~0.49M from 6th generation onwards — rising dev costs filtered low-quality titles, mobile absorbed casual buyers, leaving committed console spenders and established franchises.

<!-- Chart: Dual-axis bar — total_era_sales + avg_sales_per_game by era — to be added in Phase 3 -->

---

### 2.5 Launch Leader

**Key findings:**
- PS2 leads raw launch count at 962 first releases.
- Xbox platforms dominate launch *rate*: XOne (75.12%), X360 (73.99%), PS3 (71.91%) — directly connected to Chapter 1's NA market dominance finding. Western publishers prioritise the NA-dominant platform for day-one releases.
- DS lowest launch rate among major platforms (21.69%) despite 2nd largest library — primarily a port destination, not an original launch platform.
- Note: Year-level data only — same-year releases treated as co-launches. Exact date granularity flagged as future expansion.

---

### 2.6 Late Port Value

| Release Type | Records | Total Sales (M) | Avg Sales/Game |
|---|---|---|---|
| Launch | 6,747 | 4,141.47 | 0.61M |
| Late Port | 993 | 501.86 | 0.51M |

**Key findings:**
- Late ports average 0.51M vs launch releases at 0.61M — a 16% sales penalty for arriving after the original launch window.
- Gap smaller than expected — some ports arrive on larger install base platforms, price reductions drive volume, some include extra content (GOTY editions).
- Genre-level port penalty varies significantly — explored further in Chapter 4.

---

### 2.7 Single Game Dominance Per Platform

| Platform | Best Selling Game | Game Sales (M) | % of Platform Sales |
|---|---|---|---|
| GEN | Sonic the Hedgehog 2 | 6.03 | 21.26% |
| NES | Super Mario Bros. | 40.24 | 16.03% |
| GB | Pokemon Red/Pokemon Blue | 31.37 | 12.28% |
| Wii | Wii Sports | 82.74 | 8.93% |
| PS2 | GTA: San Andreas | 20.81 | 1.66% |
| PS | Gran Turismo | 10.95 | 1.50% |

**Key findings:**
- Early platforms show extreme single-game dominance — GEN (21.26%), NES (16.03%), GB (12.28%). One title defines the entire platform commercially.
- Hardware bundle effect confirmed as a recurring pattern: Wii Sports (bundled with Wii) at 8.93%. Tetris dominated GB's 1989 peak year but Pokemon Red/Blue edges it out for GB's lifetime best seller — two different questions, two different answers.
- Modern platforms are far more diversified — PS2's best seller represents only 1.66% of platform lifetime sales.
- The pattern confirms the market saturation story from a new angle — early gaming defined by iconic titles, modern gaming distributes sales across massive libraries.

---

## Chapter 3 — Publisher Power

### Scope
- n ≥ 30 game filter applied throughout
- Query 3.3 uses dual filter: n ≥ 30 games AND total sales ≥ 100M
- 'Unknown' and 'N/A' catch-all entries excluded from narrative conclusions

---

### 3.1 Publisher Sales Overview (Top 10)

| Publisher | Total Sales (M) | Games | Avg Sales/Game | JP Share |
|---|---|---|---|---|
| Nintendo | 1,786.54 | 702 | 2.54M | 25.49% |
| Electronic Arts | 1,110.31 | 1,350 | 0.82M | 1.26% |
| Activision | 727.46 | 975 | 0.75M | 0.90% |
| Sony Computer Entertainment | 607.50 | 683 | 0.89M | 12.20% |
| Ubisoft | 474.43 | 920 | 0.52M | 1.58% |
| Take-Two Interactive | 399.54 | 413 | 0.97M | 1.46% |
| THQ | 340.77 | 715 | 0.48M | 1.47% |
| Konami Digital Entertainment | 283.64 | 832 | 0.34M | 32.19% |
| Sega | 272.95 | 637 | 0.43M | 20.88% |
| Namco Bandai Games | 254.09 | 932 | 0.27M | 50.01% |

**Key findings:**
- Nintendo leads in both total sales (1,786M) and efficiency (2.54M avg) — dominant on both dimensions simultaneously.
- The East vs West publisher divide is stark in the JP share column: EA (1.26%), Activision (0.90%) vs Namco Bandai (50.01%), Konami (32.19%).
- Nintendo's efficiency (2.54M) is more than double Sony SCE (0.89M) — hardware + software control creates a captive audience effect.

<!-- Chart: Horizontal bar — total_global_sales by publisher (top 10) — to be added in Phase 3 -->

---

### 3.2 Market Concentration

| Publisher Group | Combined Sales (M) | Market Share |
|---|---|---|
| Top 5 publishers | 4,706.24 | 52.77% |
| Top 10 publishers | 6,257.23 | 70.16% |
| Top 20 publishers | 7,618.47 | 85.42% |
| Remaining 559 publishers | ~1,302M | ~14.58% |

**Key findings:**
- The video game publishing industry is a textbook oligopoly — 10 publishers out of 579 control 70% of the market.
- More extreme than the 80/20 rule — closer to an 85/3.5 rule: 85% of sales from 3.5% of publishers.
- Nintendo alone accounts for 20.03% of the entire global market — nearly a third of all top 10 publisher sales.
- The remaining 559 publishers (96% of all publishers) share only ~14.58% of total sales.

---

### 3.3 Publisher Efficiency Ranking

| Publisher | Avg Sales/Game | Games | Total Sales (M) |
|---|---|---|---|
| Nintendo | 2.54M | 702 | 1,786.54 |
| Microsoft Game Studios | 1.30M | 189 | 245.79 |
| Take-Two Interactive | 0.97M | 413 | 399.54 |
| Sony Computer Entertainment | 0.89M | 683 | 607.50 |
| Electronic Arts | 0.82M | 1,350 | 1,110.31 |

**Key findings:**
- Nintendo (2.54M) leads efficiency by a wide margin — hardware + software control, same captive audience effect identified for NES/GB in Chapter 2.
- Microsoft Game Studios (1.30M, 189 games) — small focused portfolio of tentpole franchises (Halo, Forza, Gears of War). Quality over quantity.
- Namco Bandai (0.27M, 932 games) and Konami (0.34M, 832 games) pursue volume strategies — large libraries, well below-market efficiency per game.

---

## Chapter 4 — Genre Intelligence

### Scope
- No n ≥ 30 filter needed — only 12 genres, all with substantial game counts
- Port performance analysis extends Chapter 2 Query 2.6 to genre level

---

### 4.1 Genre Sales Overview

| Genre | Games | Total Sales (M) | Avg Sales/Game | Global Share |
|---|---|---|---|---|
| Action | 3,315 | 1,751.17 | 0.53M | 19.63% |
| Sports | 2,345 | 1,330.92 | 0.57M | 14.92% |
| Shooter | 1,309 | 1,037.35 | 0.79M | 11.63% |
| Role-Playing | 1,486 | 927.33 | 0.62M | 10.40% |
| Platform | 886 | 831.37 | 0.94M | 9.32% |
| Adventure | 1,286 | 239.04 | 0.19M | 2.68% |

**Key findings:**
- Action leads total sales (1,751M) but Platform leads efficiency at 0.94M — the highest avg of any genre and above the 0.78M market baseline.
- Shooter punches above its weight — 4th smallest library but 3rd highest total sales and 2nd highest efficiency (0.79M).
- Adventure worst efficiency at 0.19M — broad genre definition lumps many niche titles together, linear gameplay reduces replay motivation.
- Shooter NA share: 56.16% — highest regional concentration of any genre.

<!-- Chart: Bar chart — avg_sales_per_game by genre — to be added in Phase 3 -->

---

### 4.2 Regional Genre Preference

| Genre | Global | NA Index | JP Index |
|---|---|---|---|
| Shooter | 11.63% | +1.63 | -8.67 |
| Role-Playing | 10.40% | -2.95 | +16.89 |
| Platform | 9.32% | +0.86 | +0.81 |
| Racing | 8.21% | -0.03 | -3.82 |
| Strategy | 1.96% | -0.40 | +1.87 |

**Key findings:**
- Shooter shows the largest East/West divide: NA over-indexes (+1.63) while Japan dramatically under-indexes (-8.67).
- Role-Playing is Japan's signature genre at +16.89 — nearly 3x the global average share.
- Platform is the only genre both NA (+0.86) and JP (+0.81) over-index on simultaneously — universal appeal. Mario's global reach is visible in this single number.
- NA and EU follow global averages closely — Western market preferences largely define the global baseline.

<!-- Chart: Heatmap — genre regional index (NA vs JP) — to be added in Phase 3 -->

---

### 4.3 Genre Port Performance

| Genre | Launch Avg | Port Avg | Port Penalty % |
|---|---|---|---|
| Shooter | 1.01M | 0.44M | -56.91% |
| Adventure | 0.24M | 0.11M | -56.31% |
| Fighting | 0.63M | 0.32M | -49.15% |
| Sports | 0.58M | 0.55M | -5.01% |
| Platform | 0.74M | 1.09M | +46.51% |
| Puzzle | 0.40M | 1.57M | +292.76% |

**Key findings:**
- Shooter suffers the steepest port penalty (-56.91%) — hype and community-driven, late arrival means missing the cultural moment entirely.
- Puzzle shows an extraordinary port premium (+292.76%) — casual, patient buyers discover it on new platforms without time pressure.
- Platform also outperforms as a port (+46.51%) — evergreen design holds value regardless of release timing.
- Caveat: Puzzle sample is small (118 launch, 27 port records) — interpret with caution.
- Overall pattern: story/hype-driven genres port poorly; casual/evergreen genres port well or outperform.

---

## Chapter 5 — Regional Behaviour

### Scope
- Dual filter: n ≥ 30 games AND total sales ≥ 100M throughout
- Home region manually assigned for top 16 publishers only
- Resolves the Japan thread opened in Chapter 1

---

### 5.1 Publisher Home Market Dependency

| Publisher | Home Region | Total Sales (M) | Home Dependency % |
|---|---|---|---|
| Atari | North America | 157.22 | 69.99% |
| Microsoft Game Studios | North America | 245.79 | 63.20% |
| THQ | North America | 340.77 | 61.26% |
| Activision | North America | 727.46 | 59.07% |
| Electronic Arts | North America | 1,110.31 | 53.59% |
| Namco Bandai | Japan | 254.09 | 50.01% |
| Nintendo | Japan | 1,786.54 | 25.49% |
| Sony SCE | Japan | 607.50 | 12.20% |

**Key findings:**
- NA publishers are more home-dependent — top 9 most home-dependent publishers are all NA.
- Japanese publishers are structurally export-dependent — their domestic market (14.47% of global) is too small to sustain them.
- Nintendo most globally balanced (25.49% JP, 45.72% NA, 23.44% EU) — universal game design crosses cultural boundaries.
- Namco Bandai most JP-dependent Japanese publisher (50.01%) — heavily JP-oriented IP limits Western crossover.

---

### 5.2 Japanese Publisher Domestic vs Export

| Publisher | JP (Domestic) | Western (Export) |
|---|---|---|
| Sony SCE | 12.20% | 74.56% |
| Sega | 20.88% | 70.12% |
| Nintendo | 25.49% | 69.16% |
| Capcom | 33.89% | 58.64% |
| Konami | 32.19% | 57.06% |
| Square Enix | 34.36% | 56.12% |
| Namco Bandai | 50.01% | 44.14% |

**Key findings:**
- Every major Japanese publisher earns more from Western markets than from Japan.
- Sony SCE most export-dependent at 12.20% domestic — PlayStation is a Japanese invention that became effectively a Western market product.
- Japan created the modern gaming industry but cannot sustain its own publishers commercially.

---

### 5.3 Western Publisher Japan Presence (Mirror)

| Publisher | JP Share | Western Share |
|---|---|---|
| Microsoft Game Studios | 1.33% | 91.12% |
| THQ | 1.47% | 89.06% |
| Activision | 0.90% | 88.70% |
| Disney Interactive | 0.47% | 88.35% |
| Electronic Arts | 1.26% | 87.03% |

**Key findings:**
- Every Western publisher earns less than 2% from Japan regardless of global scale.
- Average JP share across Western publishers ~1.3% vs ~29% for Japanese publishers.
- Two parallel industries sharing the same global market, almost entirely separated by regional taste.

<!-- Chart: Grouped bar — domestic vs export split per publisher — to be added in Phase 3 -->

---

## Project Summary

This project analyses the VGChartz Video Game Sales dataset (1980–2016) across five chapters and 15 queries, tracing the commercial history of the global video game industry through SQL.

**Key threads across the project:**
- The NA market dominance story (Chapter 1) explains Xbox launch rate leadership (Chapter 2), Western publisher home dependency (Chapter 5), and Shooter genre regional concentration (Chapter 4) — all connected findings from one root cause.
- The hardware bundle effect identified in Tetris/1989 (Chapter 1) resurfaces in GB peak year analysis (Chapter 2) and is confirmed as a recurring pattern across eras in Query 2.7.
- The Japan export dependency story builds across three chapters — from the 14.47% global share observation (Chapter 1) through genre taste differences (Chapter 4) to full publisher-level quantification (Chapter 5).

---

## Next Steps & Limitations

**Future expansion:**
- Add and update for visualisation layer (charts noted throughout README)
- Add platform manufacturer/family lookup table (Sony vs Nintendo vs Microsoft analysis)
- Add exact release dates for precise launch vs port sequencing
- Add Steam reviews and ratings data for quality/reception analysis
- Add publisher studio layoff data for financial health context
- Python/pandas pipeline for data ingestion and supplementary dataset joining

**Dataset limitations:**
- No official platform discontinuation dates — last_year reflects last recorded VGChartz entry only
- No manufacturer/platform family grouping — requires supplementary lookup table
- No exact release dates — year-level granularity only, co-launch detection is approximate
- No publisher geographic data in dataset — home region assignments based on analyst knowledge
- VGChartz methodology quirk — global sales sometimes independently estimated, regional columns may not sum exactly to global total
- Data coverage thins post-2016 — 2016 figures understate true lifetime sales due to collection lag
- Some platform/year entries contain VGChartz errors (DS/1985 case) — domain knowledge required to detect; automated cleaning cannot catch reality violations

*Analysis complete — Lewis FJC | June 2026*
