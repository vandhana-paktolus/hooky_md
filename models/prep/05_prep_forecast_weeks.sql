-- PREP: the next 10 weeks after the last full week (change 10 to forecast more or fewer weeks).
-- py_label = the same week one year earlier, used to look up the client's last-year revenue.
CREATE OR REPLACE TABLE prep.prep_forecast_weeks AS
WITH last AS (SELECT max(last_day) AS last_day FROM prep.prep_full_weeks)
SELECT k + 1 AS week_no, d.fiscal_week, d.fiscal_year,
       d.fiscal_week || '-' || right(CAST(d.fiscal_year AS VARCHAR), 2)           AS week_label,
       d.fiscal_week || '-' || right(CAST(d.fiscal_year - 1 AS VARCHAR), 2)       AS py_label
FROM last, range(10) AS r(k)
JOIN dim.dim_date d ON d.date = last.last_day + CAST(1 + 7 * k AS INTEGER);
