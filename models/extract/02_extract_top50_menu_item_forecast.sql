-- EXTRACT: Top 50 items per venue ('All' = every venue together), ranked by gross sales over the full weeks.
--   share_of_gross = item gross / gross of ALL items in that venue
--   forecast qty   = share_of_gross x F&B revenue forecast of that week / avg_price
-- wk01..wk10 follow extract.extract_forecast_header (week_no 1..10).
CREATE OR REPLACE TABLE extract.extract_top50_menu_item_forecast AS
WITH scoped AS (
    SELECT venue, item_name, qty, gross_sales FROM fct.fct_menu_item_sales_summary
    UNION ALL
    SELECT 'All', item_name, sum(qty), sum(gross_sales)
    FROM fct.fct_menu_item_sales_summary GROUP BY item_name
), ranked AS (
    SELECT *, gross_sales / sum(gross_sales) OVER (PARTITION BY venue) AS share_of_gross,
           gross_sales / nullif(qty, 0)                                AS avg_price,
           row_number() OVER (PARTITION BY venue ORDER BY gross_sales DESC, item_name) AS rank
    FROM scoped
    WHERE gross_sales > 0
), top AS (SELECT * FROM ranked WHERE rank <= 50)
SELECT t.venue, t.rank, t.item_name,
       round(t.gross_sales, 2)   AS gross_sales,
       round(t.qty)              AS qty,
       round(t.avg_price, 2)     AS avg_price,
       t.share_of_gross,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 1)  / t.avg_price) AS wk01,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 2)  / t.avg_price) AS wk02,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 3)  / t.avg_price) AS wk03,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 4)  / t.avg_price) AS wk04,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 5)  / t.avg_price) AS wk05,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 6)  / t.avg_price) AS wk06,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 7)  / t.avg_price) AS wk07,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 8)  / t.avg_price) AS wk08,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 9)  / t.avg_price) AS wk09,
       round(t.share_of_gross * max(h.fb_rev) FILTER (WHERE h.week_no = 10) / t.avg_price) AS wk10
FROM top t
JOIN extract.extract_forecast_header h ON h.venue = t.venue
GROUP BY t.venue, t.rank, t.item_name, t.gross_sales, t.qty, t.avg_price, t.share_of_gross
ORDER BY t.venue, t.rank;
