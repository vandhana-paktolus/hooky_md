-- PREP: every spelling of an item name -> one clean name (the spelling with the most sales).
CREATE OR REPLACE TABLE prep.prep_item_name_map AS
WITH s AS (
    SELECT item_name, trim(lower(regexp_replace(item_name, '[^a-zA-Z0-9]+', ' ', 'g'))) AS item_key,
           sum(net_sales) AS sales
    FROM prep.prep_order_items GROUP BY 1, 2)
SELECT item_name, item_key,
       first_value(item_name) OVER (PARTITION BY item_key ORDER BY sales DESC) AS item_clean
FROM s;
