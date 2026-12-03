-- FCT: sales per venue / item / fiscal week (all weeks, partial weeks flagged).
CREATE OR REPLACE TABLE fct.fct_menu_item_sales_weekly AS
SELECT l.venue, l.fiscal_year, l.fiscal_week, l.item_name,
       sum(l.qty)                       AS qty,
       sum(l.gross_sales)               AS gross_sales,
       sum(l.gross_sales - l.net_sales) AS discounts,
       sum(l.net_sales)                 AS net_sales,
       (w.fiscal_week IS NOT NULL)      AS is_full_week
FROM prep.prep_order_items_clean l
LEFT JOIN prep.prep_full_weeks w ON w.fiscal_year = l.fiscal_year AND w.fiscal_week = l.fiscal_week
GROUP BY l.venue, l.fiscal_year, l.fiscal_week, l.item_name, (w.fiscal_week IS NOT NULL);
