-- ============================================================
-- Video Game Sales Analysis — Data Cleaning Script
-- Dataset : VGChartz Video Game Sales (Gregory Smith, Kaggle)
-- Source  : vgsales.csv | Coverage: 1980–2016
-- Author  : Lewis FJC
-- ============================================================


-- ============================================================
-- SECTION 1: SETUP & INGESTION
-- ============================================================

DROP DATABASE IF EXISTS `Video_Games_Analysis`;
CREATE DATABASE `Video_Games_Analysis`;
USE `Video_Games_Analysis`;

-- Year column is created as TEXT to safely handle 'N/A' string values
-- in the source CSV. It will be converted to INT after cleaning.
CREATE TABLE video_games_sales_1_original (
  `Rank`       INT,
  Name         VARCHAR(255),
  Platform     VARCHAR(50),
  Year         TEXT,
  Genre        VARCHAR(50),
  Publisher    VARCHAR(100),
  NA_Sales     DECIMAL(8,2),
  EU_Sales     DECIMAL(8,2),
  JP_Sales     DECIMAL(8,2),
  Other_Sales  DECIMAL(8,2),
  Global_Sales DECIMAL(8,2)
);

-- Note: Run SHOW VARIABLES LIKE 'secure_file_priv'; to confirm the allowed upload path before executing LOAD DATA INFILE.
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/1. Gregory Smith/vgsales.csv'
INTO TABLE video_games_sales_1_original
  FIELDS TERMINATED BY ','
  ENCLOSED BY '"'
  LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Row count after ingestion (expected: 16,598)
SELECT COUNT(*) AS total_rows FROM video_games_sales_1_original;


-- ============================================================
-- SECTION 2: YEAR COLUMN CLEANING
-- ============================================================

-- Source CSV contains 'N/A' strings in the Year column.
-- Convert to NULL first, then alter column type from TEXT to INT.
UPDATE video_games_sales_1_original
SET Year = NULL
WHERE Year = '' OR Year = 'N/A';

ALTER TABLE video_games_sales_1_original
MODIFY COLUMN Year INT;


-- ============================================================
-- SECTION 3: NULL AUDIT
-- ============================================================

-- Check for NULLs across all key columns and zero-sales rows.
-- Results:
--   null_years    : 270 rows (retained — valid for non-temporal queries)
--   null_genres   : 0
--   null_publishers: 0
--   null_names    : 0
--   null_platforms: 0
--   zero_sales    : rows where all regional sales round to 0.00
--                   (treated as genuine low or unreported sales, retained)
SELECT 
  COUNT(*)                                          AS total_rows,
  COUNT(*) - COUNT(Name)                            AS null_names,
  COUNT(*) - COUNT(Platform)                        AS null_platforms,
  COUNT(*) - COUNT(Year)                            AS null_years,
  COUNT(*) - COUNT(Genre)                           AS null_genres,
  COUNT(*) - COUNT(Publisher)                       AS null_publishers,
  SUM(CASE WHEN Global_Sales = 0 THEN 1 ELSE 0 END) AS zero_global_sales
FROM video_games_sales_1_original;


-- ============================================================
-- SECTION 4: DUPLICATE INVESTIGATION & REMOVAL
-- ============================================================

-- Identify duplicate entries (same Name, Platform, Year).
SELECT Name, Platform, Year, COUNT(*) AS duplicates
FROM video_games_sales_1_original
GROUP BY Name, Platform, Year
HAVING COUNT(*) > 1
ORDER BY duplicates DESC;

-- Duplicate 1: Madden NFL 13 (PS3)
-- Rank 604 is the primary ranked entry.
-- Rank 16130 is a VGChartz catch-all row for late-reported sales.
-- Decision: Keep Rank 604, delete Rank 16130.
SELECT * FROM video_games_sales_1_original
WHERE Name = 'Madden NFL 13' AND Platform = 'PS3';

DELETE FROM video_games_sales_1_original
WHERE `Rank` = 16130;

-- Duplicate 2: Wii de Asobu: Metroid Prime (Wii)
-- Both rows are identical with no distinguishing rank difference.
-- Decision: Delete Rank 15002 (arbitrary — rows are identical).
SELECT * FROM video_games_sales_1_original
WHERE Name = 'Wii de Asobu: Metroid Prime' AND Platform = 'Wii';

DELETE FROM video_games_sales_1_original
WHERE `Rank` = 15002;


-- ============================================================
-- SECTION 5: YEAR RANGE VALIDATION
-- ============================================================

-- Confirm overall year range.
-- Result: 1980 – 2020 (with sparse coverage post-2016).
SELECT MIN(Year) AS earliest_year, MAX(Year) AS latest_year
FROM video_games_sales_1_original;

-- Check for gaps in year coverage.
-- Result: Continuous 1980–2016. Only 4 rows exist for 2017–2020
-- with incomplete sales data — excluded from analysis table.
SELECT
  Year,
  LAG(Year) OVER (ORDER BY Year)                        AS previous_year,
  Year - LAG(Year) OVER (ORDER BY Year)                 AS gap
FROM (
  SELECT DISTINCT Year
  FROM video_games_sales_1_original
  WHERE Year IS NOT NULL
) t
ORDER BY Year;


-- ============================================================
-- SECTION 6: UNKNOWN PUBLISHER INVESTIGATION
-- ============================================================

-- Assess the impact of 'Unknown' publisher entries.
-- Result: ~0.39% of total global sales — safely ignorable in
-- publisher-level analysis. Rows retained in dataset.
SELECT
  Publisher,
  COUNT(*)                                                        AS game_count,
  ROUND(SUM(Global_Sales), 2)                                     AS total_sales,
  ROUND(SUM(Global_Sales) /
    (SELECT SUM(Global_Sales) FROM video_games_sales_1_original)
    * 100, 2)                                                     AS pct_of_total_sales
FROM video_games_sales_1_original
WHERE Publisher = 'Unknown'
GROUP BY Publisher;


-- ============================================================
-- SECTION 7: CREATE CLEAN ANALYSIS TABLE
-- ============================================================

-- vgsales_clean excludes:
--   (a) Rows with Year > 2016 (only 4 rows, incomplete coverage)
--   (b) The two duplicate rows removed above (Ranks 16130 & 15002
--       already deleted, filter included for documentation clarity)
-- NULL Year rows are retained for non-temporal analysis.
DROP TABLE IF EXISTS vgsales_clean;
CREATE TABLE vgsales_clean AS
SELECT *
FROM video_games_sales_1_original
WHERE (Year <= 2016 OR Year IS NULL)
  AND `Rank` NOT IN (16130, 15002);

-- Row count validation
-- Original : 16,598 rows
-- Removed  : 4 (Year > 2016) + 2 (duplicates) = 6
-- Expected : 16,592 rows
SELECT COUNT(*) AS clean_row_count FROM vgsales_clean;


-- ============================================================
-- END OF CLEANING SCRIPT
-- ============================================================


-- ============================================================
-- [SAVED FOR EDA] Genre Sales Overview
-- Moved here for reference — belongs in analysis, not cleaning.
-- ============================================================

-- Genre breakdown: total sales, avg per game, market share
SELECT
  Genre,
  COUNT(*)                                                        AS game_count,
  ROUND(SUM(Global_Sales), 2)                                     AS total_sales,
  ROUND(AVG(Global_Sales), 2)                                     AS avg_sales_per_game,
  ROUND(MAX(Global_Sales), 2)                                     AS best_selling_game,
  ROUND(SUM(Global_Sales) /
    (SELECT SUM(Global_Sales) FROM video_games_sales_1_original)
    * 100, 2)                                                     AS pct_of_market
FROM video_games_sales_1_original
GROUP BY Genre
ORDER BY avg_sales_per_game DESC;

-- Late Amendment — DS year error detected during EDA (Chapter 2)
-- 'Strongest Tokyo University Shogi DS' recorded as Year 1985 —
-- impossible since DS launched in 2004. Year set to NULL.
UPDATE vgsales_clean
SET Year = NULL
WHERE Platform = 'DS'
AND Name = 'Strongest Tokyo University Shogi DS'
AND Year = 1985;
