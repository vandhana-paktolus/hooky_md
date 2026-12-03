-- FCT: sales per venue / item over all full weeks. Price = gross / quantity (as in the client's workbook).
CREATE OR REPLACE TABLE fct.fct_menu_item_sales_summary AS
SELECT venue, item_name,
       sum(qty)         AS qty,
       sum(gross_sales) AS gross_sales,
       sum(discounts)   AS discounts,
       sum(net_sales)   AS net_sales,
       sum(gross_sales) / nullif(sum(qty), 0) AS avg_price
FROM fct.fct_menu_item_sales_weekly
WHERE is_full_week
GROUP BY venue, item_name;
