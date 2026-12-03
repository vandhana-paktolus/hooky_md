-- FCT: revenue forecast per venue and forecast week  (ASSUMPTION - the client's own method is not known yet).
--   base_revenue   = average weekly net sales of the 4 latest full weeks
--   seasonal_index = client's revenue for the same week last year / client's average for the 4 base weeks last year
--                    (venues not in the client's table use the average index of the others)
--   forecast_rev   = base_revenue x seasonal_index
--   fb_rev         = forecast_rev x F&B %
CREATE OR REPLACE TABLE fct.fct_venue_revenue_forecast AS
WITH base AS (
    SELECT s.venue, sum(s.net_sales) / 4 AS base_revenue
    FROM fct.fct_menu_item_sales_weekly s
    JOIN prep.prep_base_weeks b ON b.fiscal_year = s.fiscal_year AND b.fiscal_week = s.fiscal_week
    GROUP BY s.venue
), ly_base AS (
    SELECT g.venue, avg(g.amount) AS ly_base_revenue
    FROM base.base_client_ly_revenue g
    JOIN prep.prep_base_weeks b ON b.py_label = g.week
    GROUP BY g.venue
), idx AS (                                    -- index for venues that are in the client's table
    SELECT f.week_no, g.venue, g.amount AS ly_week_revenue, g.amount / lb.ly_base_revenue AS seasonal_index
    FROM prep.prep_forecast_weeks f
    JOIN base.base_client_ly_revenue g ON g.week = f.py_label
    JOIN ly_base lb ON lb.venue = g.venue
), avg_idx AS (
    SELECT week_no, avg(seasonal_index) AS avg_index FROM idx GROUP BY week_no
)
SELECT v.venue, f.week_no, f.week_label, f.fiscal_week,
       b.base_revenue,
       i.ly_week_revenue,
       COALESCE(i.seasonal_index, a.avg_index)       AS seasonal_index,
       (i.seasonal_index IS NULL)                    AS index_is_assumed,
       b.base_revenue * COALESCE(i.seasonal_index, a.avg_index)                 AS forecast_rev,
       v.fb_pct,
       b.base_revenue * COALESCE(i.seasonal_index, a.avg_index) * v.fb_pct      AS fb_rev
FROM dim.dim_venue v
JOIN base b             ON b.venue = v.venue
CROSS JOIN prep.prep_forecast_weeks f
LEFT JOIN idx i         ON i.venue = v.venue AND i.week_no = f.week_no
LEFT JOIN avg_idx a     ON a.week_no = f.week_no;
