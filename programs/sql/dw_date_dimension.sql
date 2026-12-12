-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 1: Dimensional Modeling - the Date (Time) Dimension
-- Generates a complete date dimension for 2024-2025 with generate_series:
-- smart surrogate key (yyyymmdd), calendar and fiscal hierarchies (Nepal's
-- fiscal year starts mid-July, approximated as 16 July), weekday/weekend
-- flags, holidays, and shows why a date table beats date functions in the
-- fact query (grouping by fiscal quarter, counting working days).
-- Dialect: PostgreSQL (generate_series, to_char, EXTRACT, ISO week)
-- Run: psql -d testdb -f dw_date_dimension.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dw_date CASCADE;
CREATE SCHEMA dw_date;
SET search_path TO dw_date;

CREATE TABLE dim_date (
    date_key        INTEGER PRIMARY KEY,         -- yyyymmdd
    full_date       DATE NOT NULL UNIQUE,
    day_of_month    SMALLINT,
    day_name        TEXT,
    day_of_week_iso SMALLINT,                    -- 1 = Monday ... 7 = Sunday
    iso_week        SMALLINT,
    month_num       SMALLINT,
    month_name      TEXT,
    quarter         SMALLINT,
    year            SMALLINT,
    year_month      TEXT,                        -- '2024-03'
    fiscal_year     TEXT,                        -- 'FY2024/25'
    fiscal_quarter  SMALLINT,
    is_weekend      BOOLEAN,                     -- Saturday is the weekly holiday in Nepal
    is_holiday      BOOLEAN DEFAULT FALSE,
    holiday_name    TEXT
);

INSERT INTO dim_date (date_key, full_date, day_of_month, day_name, day_of_week_iso, iso_week,
                      month_num, month_name, quarter, year, year_month,
                      fiscal_year, fiscal_quarter, is_weekend)
SELECT to_char(d, 'YYYYMMDD')::INTEGER,
       d::DATE,
       EXTRACT(DAY FROM d),
       to_char(d, 'FMDay'),
       EXTRACT(ISODOW FROM d),
       EXTRACT(WEEK FROM d),
       EXTRACT(MONTH FROM d),
       to_char(d, 'FMMonth'),
       EXTRACT(QUARTER FROM d),
       EXTRACT(YEAR FROM d),
       to_char(d, 'YYYY-MM'),
       -- fiscal year starts 16 July: shift the date back by (July 16 - Jan 1)
       'FY' || EXTRACT(YEAR FROM (d - INTERVAL '6 months 15 days'))::INT || '/' ||
           lpad(((EXTRACT(YEAR FROM (d - INTERVAL '6 months 15 days'))::INT + 1) % 100)::TEXT, 2, '0'),
       EXTRACT(QUARTER FROM (d - INTERVAL '6 months 15 days')),
       EXTRACT(ISODOW FROM d) = 6
FROM generate_series(DATE '2024-01-01', DATE '2025-12-31', INTERVAL '1 day') AS g(d);

-- Holidays (sample fixed-date entries; lunar festivals change yearly)
UPDATE dim_date SET is_holiday = TRUE, holiday_name = v.name
FROM (VALUES (DATE '2024-01-11', 'Prithvi Jayanti'), (DATE '2024-05-01', 'Labour Day'),
             (DATE '2024-05-28', 'Republic Day'), (DATE '2024-09-19', 'Constitution Day'),
             (DATE '2024-10-12', 'Dashain (Vijaya Dashami)'), (DATE '2024-11-01', 'Tihar (Laxmi Puja)'),
             (DATE '2025-05-01', 'Labour Day'), (DATE '2025-05-29', 'Republic Day'))
     AS v(day, name)
WHERE full_date = v.day;

SELECT COUNT(*) AS days, MIN(full_date), MAX(full_date) FROM dim_date;
SELECT * FROM dim_date WHERE full_date IN (DATE '2024-07-15', DATE '2024-07-16', DATE '2025-01-01')
ORDER BY full_date;

-- Working days per month (not Saturday, not a holiday)
SELECT year_month,
       COUNT(*) FILTER (WHERE NOT is_weekend AND NOT is_holiday) AS working_days,
       COUNT(*) FILTER (WHERE is_holiday) AS holidays
FROM dim_date WHERE year = 2024 GROUP BY year_month ORDER BY year_month;

-- A small fact table keyed by date_key
CREATE TABLE fact_daily_sales (date_key INTEGER REFERENCES dim_date, revenue NUMERIC(10,2));
INSERT INTO fact_daily_sales
SELECT date_key, 1000 + (date_key % 97) * 10
FROM dim_date WHERE full_date BETWEEN DATE '2024-06-01' AND DATE '2024-12-31';

-- Group by FISCAL quarter: trivial with the dimension, awkward with date functions
SELECT d.fiscal_year, d.fiscal_quarter, SUM(f.revenue) AS revenue, COUNT(*) AS days
FROM fact_daily_sales f JOIN dim_date d USING (date_key)
GROUP BY d.fiscal_year, d.fiscal_quarter ORDER BY 1, 2;

-- Weekend vs weekday vs holiday revenue per day
SELECT CASE WHEN d.is_holiday THEN 'holiday' WHEN d.is_weekend THEN 'Saturday' ELSE 'working day' END AS kind,
       ROUND(AVG(f.revenue), 2) AS avg_daily_revenue, COUNT(*) AS days
FROM fact_daily_sales f JOIN dim_date d USING (date_key)
GROUP BY 1 ORDER BY 1;

SET search_path TO public;
DROP SCHEMA dw_date CASCADE;
