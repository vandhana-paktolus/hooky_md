-- DIM: 4-4-5 fiscal calendar (weeks run Friday to Thursday). One row per date.
CREATE OR REPLACE TABLE dim.dim_date AS
WITH spine AS (
    SELECT CAST(unnest(generate_series(DATE '2025-01-01', DATE '2027-12-31', INTERVAL 1 DAY)) AS DATE) AS date
), anchors AS (                       -- fiscal year start = Friday on or before 31 Dec
    SELECT make_date(y, 12, 31) - CAST((dayofweek(make_date(y, 12, 31)) - 5 + 7) % 7 AS INTEGER) AS fy_start
    FROM (SELECT unnest(range(2023, 2028)) AS y)
), dated AS (                         -- each date gets the latest start on or before it
    SELECT s.date, (SELECT max(a.fy_start) FROM anchors a WHERE a.fy_start <= s.date) AS fy_start FROM spine s
), wk AS (
    SELECT date, fy_start,
           CAST(date_diff('day', fy_start, date) // 7 AS INTEGER) + 1 AS wk_no,       -- week of the year
           CAST(date_diff('day', fy_start, date) AS INTEGER) + 1      AS day_count    -- day of the year
    FROM dated
), q AS (
    SELECT *, CAST(ceil(wk_no / 13.0) AS INTEGER) AS fq,                               -- quarter = 13 weeks
           CASE WHEN (wk_no - 1) % 13 BETWEEN 0 AND 3 THEN 1                           -- weeks 1-4  : 1st period
                WHEN (wk_no - 1) % 13 BETWEEN 4 AND 7 THEN 2                           -- weeks 5-8  : 2nd period
                ELSE 3 END AS piq                                                      -- weeks 9-13 : 3rd period (5 weeks)
    FROM wk
)
SELECT date,
       dayname(date)                                  AS day,
       year(fy_start) + 1                             AS fiscal_year,
       fq                                             AS fiscal_quarter,
       (fq - 1) * 3 + piq                             AS period_number,
       'P' || ((fq - 1) * 3 + piq) || 'W' ||
         CASE piq WHEN 1 THEN wk_no - (fq - 1) * 13
                  WHEN 2 THEN wk_no - ((fq - 1) * 13 + 4)
                  ELSE        wk_no - ((fq - 1) * 13 + 8) END AS fiscal_week,
       wk_no                                          AS fiscal_week_count,
       day_count
FROM q;
