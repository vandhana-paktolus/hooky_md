-- EXTRACT: the three header rows of the report (Revenue Forecast, F&B Revenue Forecast, Fiscal Week).
-- venue = 'All' is the total of every venue.
CREATE OR REPLACE TABLE extract.extract_forecast_header AS
SELECT venue, week_no, week_label, fiscal_week,
       round(forecast_rev, 2) AS forecast_rev, round(fb_rev, 2) AS fb_rev
FROM fct.fct_venue_revenue_forecast
UNION ALL
SELECT 'All', week_no, week_label, fiscal_week,
       round(sum(forecast_rev), 2), round(sum(fb_rev), 2)
FROM fct.fct_venue_revenue_forecast
GROUP BY week_no, week_label, fiscal_week;
