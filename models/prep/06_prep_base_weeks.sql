-- PREP: the 4 latest full weeks. Their average is the 'base' level of each venue.
CREATE OR REPLACE TABLE prep.prep_base_weeks AS
SELECT fiscal_year, fiscal_week,
       fiscal_week || '-' || right(CAST(fiscal_year - 1 AS VARCHAR), 2) AS py_label    -- same week last year
FROM prep.prep_full_weeks
ORDER BY first_day DESC
LIMIT 4;
