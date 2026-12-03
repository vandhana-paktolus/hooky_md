-- PREP: item lines with the clean item name and the fiscal week added.
CREATE OR REPLACE TABLE prep.prep_order_items_clean AS
SELECT l.order_guid, l.business_date, l.venue,
       d.fiscal_year, d.fiscal_week,
       m.item_clean                               AS item_name,
       COALESCE(l.sales_category_guid, 'Unknown') AS sales_category,   -- Toast category id (names are not in the dump)
       l.qty, l.gross_sales, l.net_sales, l.tax
FROM prep.prep_order_items l
JOIN prep.prep_item_name_map m ON m.item_name = l.item_name
JOIN dim.dim_date d       ON d.date = l.business_date;
