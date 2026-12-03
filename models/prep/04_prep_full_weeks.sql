-- PREP: only the weeks that have all 7 days of data (a partial week would pull the averages down).
CREATE OR REPLACE TABLE prep.prep_full_weeks AS
SELECT fiscal_year, fiscal_week,
       min(business_date) AS first_day, max(business_date) AS last_day
FROM prep.prep_order_items_clean
GROUP BY 1, 2
HAVING count(DISTINCT business_date) = 7;
