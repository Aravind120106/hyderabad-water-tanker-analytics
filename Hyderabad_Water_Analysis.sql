-- =====================================================================
-- Hyderabad Urban Water Intelligence | HMWSSB Water Tanker Analytics
-- Source: Hyderabad_Tanker_Master.csv (Nov 2022, Jan 2023, Nov 2023)
-- Dialect: ANSI SQL (tested on SQLite; works on PostgreSQL / SQL Server
--          with minor type changes). Run sections in order.
-- =====================================================================

-- 1. STAGING (raw CSV load) -------------------------------------------
DROP TABLE IF EXISTS stg_tanker_master;
CREATE TABLE stg_tanker_master (
    year          INTEGER,
    month         INTEGER,
    division      INTEGER,
    section       VARCHAR(100),
    noofbookings  INTEGER,
    delivered     INTEGER
);
-- Load Hyderabad_Tanker_Master.csv into stg_tanker_master with your
-- tool's import wizard (header row = yes).

-- 2. STAR SCHEMA -------------------------------------------------------
DROP TABLE IF EXISTS fact_tanker_bookings;
DROP TABLE IF EXISTS dim_section;
DROP TABLE IF EXISTS dim_division;
DROP TABLE IF EXISTS dim_period;

CREATE TABLE dim_period (
    period_key   INTEGER PRIMARY KEY,           -- yyyymm
    year         INTEGER,
    month        INTEGER,
    period_label VARCHAR(10)
);
INSERT INTO dim_period
SELECT DISTINCT year*100+month, year, month,
       CASE month WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar'
                  WHEN 4 THEN 'Apr' WHEN 5 THEN 'May' WHEN 6 THEN 'Jun'
                  WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep'
                  WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' ELSE 'Dec' END
       || ' ' || year
FROM stg_tanker_master;

CREATE TABLE dim_division (
    division_id   INTEGER PRIMARY KEY,
    division_name VARCHAR(20)
);
INSERT INTO dim_division
SELECT DISTINCT division, 'Division ' || division FROM stg_tanker_master;

CREATE TABLE dim_section (
    section_id   INTEGER PRIMARY KEY,
    division_id  INTEGER REFERENCES dim_division(division_id),
    section_name VARCHAR(100),
    UNIQUE (division_id, section_name)
);
INSERT INTO dim_section (division_id, section_name)
SELECT DISTINCT division, TRIM(section) FROM stg_tanker_master
ORDER BY 1, 2;

CREATE TABLE fact_tanker_bookings (
    fact_id     INTEGER PRIMARY KEY,
    period_key  INTEGER REFERENCES dim_period(period_key),
    division_id INTEGER REFERENCES dim_division(division_id),
    section_id  INTEGER REFERENCES dim_section(section_id),
    bookings    INTEGER,
    delivered   INTEGER,
    CHECK (delivered <= bookings)
);
INSERT INTO fact_tanker_bookings (period_key, division_id, section_id, bookings, delivered)
SELECT s.year*100+s.month, s.division, d.section_id, s.noofbookings, s.delivered
FROM stg_tanker_master s
JOIN dim_section d ON d.division_id = s.division AND d.section_name = TRIM(s.section);

-- 3. ANALYTICS VIEWS ---------------------------------------------------
DROP VIEW IF EXISTS division_tanker_performance;
CREATE VIEW division_tanker_performance AS
SELECT  f.division_id,
        dv.division_name,
        COUNT(DISTINCT f.section_id)                          AS total_sections,
        SUM(f.bookings)                                       AS total_bookings,
        SUM(f.delivered)                                      AS total_delivered,
        SUM(f.bookings) - SUM(f.delivered)                    AS pending_bookings,
        ROUND(100.0 * SUM(f.delivered) / SUM(f.bookings), 2)  AS delivery_rate_pct
FROM fact_tanker_bookings f
JOIN dim_division dv ON dv.division_id = f.division_id
GROUP BY f.division_id, dv.division_name;

DROP VIEW IF EXISTS section_tanker_performance;
CREATE VIEW section_tanker_performance AS
SELECT  s.section_name, s.division_id,
        SUM(f.bookings)  AS total_bookings,
        SUM(f.delivered) AS total_delivered,
        SUM(f.bookings) - SUM(f.delivered) AS pending_bookings
FROM fact_tanker_bookings f
JOIN dim_section s ON s.section_id = f.section_id
GROUP BY s.section_name, s.division_id;

DROP VIEW IF EXISTS monthly_tanker_trend;
CREATE VIEW monthly_tanker_trend AS
SELECT  p.period_key, p.period_label,
        SUM(f.bookings)  AS total_bookings,
        SUM(f.delivered) AS total_delivered,
        SUM(f.bookings) - SUM(f.delivered) AS pending_bookings,
        ROUND(100.0 * SUM(f.delivered) / SUM(f.bookings), 2) AS delivery_rate_pct
FROM fact_tanker_bookings f
JOIN dim_period p ON p.period_key = f.period_key
GROUP BY p.period_key, p.period_label;

-- 4. ANALYSIS QUERIES --------------------------------------------------
-- 4a. Divisions ranked by bookings (your original query, now backed by a real view)
SELECT * FROM division_tanker_performance ORDER BY total_bookings DESC;

-- 4b. Top 10 sections
SELECT * FROM section_tanker_performance ORDER BY total_bookings DESC LIMIT 10;

-- 4c. Monthly trend
SELECT * FROM monthly_tanker_trend ORDER BY period_key;

-- 4d. Share of bookings by division (window function)
SELECT division_name, total_bookings,
       ROUND(100.0 * total_bookings / SUM(total_bookings) OVER (), 2) AS pct_of_total
FROM division_tanker_performance ORDER BY total_bookings DESC;

-- 4e. Data-quality checks (should all return 0 rows)
SELECT * FROM fact_tanker_bookings WHERE delivered > bookings;
SELECT period_key, section_id, COUNT(*) FROM fact_tanker_bookings
GROUP BY period_key, section_id HAVING COUNT(*) > 1;

-- 4f. Demand concentration: cumulative share of bookings by division (Pareto)
SELECT division_name, total_bookings,
       ROUND(100.0 * SUM(total_bookings) OVER (ORDER BY total_bookings DESC) / SUM(total_bookings) OVER (), 2) AS cumulative_pct
FROM division_tanker_performance ORDER BY total_bookings DESC;

-- 4g. Demand intensity: average bookings per section by division
SELECT division_name, total_sections, total_bookings,
       ROUND(1.0 * total_bookings / total_sections, 1) AS avg_bookings_per_section
FROM division_tanker_performance ORDER BY avg_bookings_per_section DESC;

-- 4h. Same section, Nov 2022 vs Nov 2023 (sections present in both)
SELECT s.section_name,
       SUM(CASE WHEN f.period_key = 202211 THEN f.bookings END) AS nov_2022,
       SUM(CASE WHEN f.period_key = 202311 THEN f.bookings END) AS nov_2023,
       SUM(CASE WHEN f.period_key = 202311 THEN f.bookings END)
     - SUM(CASE WHEN f.period_key = 202211 THEN f.bookings END) AS change
FROM fact_tanker_bookings f JOIN dim_section s ON s.section_id = f.section_id
WHERE f.period_key IN (202211, 202311)
GROUP BY s.section_name
HAVING COUNT(DISTINCT f.period_key) = 2
ORDER BY change;
