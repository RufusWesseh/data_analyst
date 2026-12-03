-- ============================================================================
-- PART 1: DATA CLEANING & TRANSFORMATION
-- ============================================================================

-- 1.1 Clean Organisation Units (Master District & Parent Region Lookup)
DROP TABLE IF EXISTS clean_org_units;
CREATE TABLE clean_org_units AS
SELECT DISTINCT
    UPPER(TRIM("Organisation unit")) AS district_name,
    UPPER(TRIM("Parent")) AS region_name
FROM "organisation_units"
WHERE "Organisation unit" IS NOT NULL
  AND TRIM("Organisation unit") != '';


-- 1.2 Clean Malaria Data & Calculate Positivity Rate
DROP TABLE IF EXISTS clean_malaria;
CREATE TABLE clean_malaria AS
SELECT 
    UPPER(TRIM("Organisation unit")) AS district_name,
    TRIM("Period") AS period,
    
    -- Aggregate confirmed/positive malaria cases
    SUM(CASE 
        WHEN LOWER("Data") LIKE '%confirmed%' OR LOWER("Data") LIKE '%positive%' 
        THEN CAST("Value" AS REAL) 
    END) AS confirmed_cases,
    
    -- Aggregate total malaria tests conducted
    SUM(CASE 
        WHEN LOWER("Data") LIKE '%test%' 
        THEN CAST("Value" AS REAL) 
    END) AS tests_conducted,
    
    -- Calculate Positivity Rate = (confirmed / tests) * 100
    CASE 
        WHEN SUM(CASE WHEN LOWER("Data") LIKE '%test%' THEN CAST("Value" AS REAL) END) > 0 
        THEN ROUND(
            (SUM(CASE WHEN LOWER("Data") LIKE '%confirmed%' OR LOWER("Data") LIKE '%positive%' THEN CAST("Value" AS REAL) END) * 100.0) / 
             SUM(CASE WHEN LOWER("Data") LIKE '%test%' THEN CAST("Value" AS REAL) END), 2
        )
        ELSE NULL 
    END AS positivity_rate,
    
    -- Flag anomalies where confirmed cases exceed tests conducted (> 100%)
    CASE 
        WHEN SUM(CASE WHEN LOWER("Data") LIKE '%test%' THEN CAST("Value" AS REAL) END) > 0 
             AND ((SUM(CASE WHEN LOWER("Data") LIKE '%confirmed%' OR LOWER("Data") LIKE '%positive%' THEN CAST("Value" AS REAL) END) * 100.0) / 
                   SUM(CASE WHEN LOWER("Data") LIKE '%test%' THEN CAST("Value" AS REAL) END)) > 100 
        THEN 'ERROR: Positivity > 100%'
        ELSE 'OK'
    END AS quality_flag
FROM "malaria"
WHERE "Organisation unit" IS NOT NULL
  AND TRIM("Organisation unit") != ''
GROUP BY UPPER(TRIM("Organisation unit")), TRIM("Period");


-- 1.3 Clean Maternal Health Data
DROP TABLE IF EXISTS clean_maternal;
CREATE TABLE clean_maternal AS
SELECT 
    UPPER(TRIM("Organisation unit")) AS district_name,
    TRIM("Period") AS period,
    TRIM("Data") AS indicator_name,
    CAST("Value" AS REAL) AS maternal_value
FROM "maternal_health"
WHERE "Organisation unit" IS NOT NULL
  AND TRIM("Organisation unit") != '';


-- 1.4 Clean Immunisation Data
DROP TABLE IF EXISTS clean_immunisation;
CREATE TABLE clean_immunisation AS
SELECT 
    UPPER(TRIM("Organisation unit")) AS district_name,
    TRIM("Period") AS period,
    TRIM("Data") AS indicator_name,
    CAST("Value" AS REAL) AS immunisation_value
FROM "Immunisation"
WHERE "Organisation unit" IS NOT NULL
  AND TRIM("Organisation unit") != '';


-- ============================================================================
-- PART 2: ANALYTICAL OUTPUT QUERIES
-- Note: Replace '(SELECT MAX(period) FROM clean_malaria)' with your exact latest
-- month string (e.g., 'September 2026') if text sorting selects an earlier month.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- OUTPUT 1: District Malaria Summary (Most Recent Month, Ranked High to Low)
-- Exported to: task2/outputs/district_malaria_summary.csv
-- ----------------------------------------------------------------------------
SELECT 
    m.district_name,
    o.region_name,
    m.period,
    m.confirmed_cases,
    m.tests_conducted,
    m.positivity_rate,
    m.quality_flag
FROM clean_malaria m
LEFT JOIN clean_org_units o 
    ON m.district_name = o.district_name
WHERE m.period = (SELECT MAX(period) FROM clean_malaria)
ORDER BY m.positivity_rate DESC;


-- ----------------------------------------------------------------------------
-- OUTPUT 2: 12-Month National Malaria Trend
-- Exported to: task2/outputs/national_malaria_trend.csv
-- ----------------------------------------------------------------------------
SELECT 
    period,
    SUM(confirmed_cases) AS total_confirmed_cases,
    SUM(tests_conducted) AS total_tests_conducted,
    ROUND((SUM(confirmed_cases) * 100.0) / NULLIF(SUM(tests_conducted), 0), 2) AS national_positivity_rate
FROM clean_malaria
GROUP BY period
ORDER BY period ASC;


-- ----------------------------------------------------------------------------
-- OUTPUT 3: Data Completeness Check (% of 12 Months Reported)
-- Note: Sorted ascending so the top 3 rows identify the 3 lowest-reporting districts.
-- Exported to: task2/outputs/data_completeness_check.csv
-- ----------------------------------------------------------------------------
WITH all_districts AS (
    SELECT DISTINCT district_name FROM clean_org_units
),
malaria_comp AS (
    SELECT district_name, COUNT(DISTINCT period) AS reported_months
    FROM clean_malaria 
    WHERE confirmed_cases IS NOT NULL 
    GROUP BY district_name
),
maternal_comp AS (
    SELECT district_name, COUNT(DISTINCT period) AS reported_months
    FROM clean_maternal 
    WHERE maternal_value IS NOT NULL 
    GROUP BY district_name
),
imm_comp AS (
    SELECT district_name, COUNT(DISTINCT period) AS reported_months
    FROM clean_immunisation 
    WHERE immunisation_value IS NOT NULL 
    GROUP BY district_name
)
SELECT 
    d.district_name,
    ROUND(COALESCE(m.reported_months, 0) * 100.0 / 12, 1) AS malaria_completeness_pct,
    ROUND(COALESCE(mat.reported_months, 0) * 100.0 / 12, 1) AS maternal_completeness_pct,
    ROUND(COALESCE(i.reported_months, 0) * 100.0 / 12, 1) AS immunisation_completeness_pct,
    ROUND((COALESCE(m.reported_months, 0) + COALESCE(mat.reported_months, 0) + COALESCE(i.reported_months, 0)) * 100.0 / 36, 1) AS overall_completeness_pct
FROM all_districts d
LEFT JOIN malaria_comp m ON d.district_name = m.district_name
LEFT JOIN maternal_comp mat ON d.district_name = mat.district_name
LEFT JOIN imm_comp i ON d.district_name = i.district_name
ORDER BY overall_completeness_pct ASC;


-- ----------------------------------------------------------------------------
-- OUTPUT 4: Combined District Summary (Most Recent Month — Superset Input)
-- Exported to: task2/outputs/combined_district_summary.csv
-- ----------------------------------------------------------------------------
SELECT 
    o.district_name,
    o.region_name,
    (SELECT MAX(period) FROM clean_malaria) AS period,
    m.confirmed_cases AS malaria_confirmed_cases,
    m.tests_conducted AS malaria_tests_conducted,
    m.positivity_rate AS malaria_positivity_rate,
    m.quality_flag AS malaria_quality_flag,
    mat.maternal_value AS maternal_health_value,
    imm.immunisation_value AS immunisation_value
FROM clean_org_units o
LEFT JOIN clean_malaria m 
    ON o.district_name = m.district_name 
    AND m.period = (SELECT MAX(period) FROM clean_malaria)
LEFT JOIN clean_maternal mat 
    ON o.district_name = mat.district_name 
    AND mat.period = (SELECT MAX(period) FROM clean_malaria)
LEFT JOIN clean_immunisation imm 
    ON o.district_name = imm.district_name 
    AND imm.period = (SELECT MAX(period) FROM clean_malaria)
ORDER BY o.district_name ASC;
