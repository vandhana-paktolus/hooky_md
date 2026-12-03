-- PREP: opens the order JSON (order -> checks -> items). One row per item sold. Voided / deleted orders, checks and items are left out.
CREATE OR REPLACE TABLE prep.prep_order_items AS
WITH o AS (
    SELECT order_guid, business_date, toast_restaurant_name, CAST(raw_payload AS JSON) AS p
    FROM base.base_toast_orders
    WHERE NOT voided AND NOT deleted
), c AS (
    SELECT order_guid, business_date, toast_restaurant_name,
           unnest(from_json(p -> 'checks', '["JSON"]')) AS chk FROM o
), s AS (
    SELECT order_guid, business_date, toast_restaurant_name, chk,
           unnest(from_json(chk -> 'selections', '["JSON"]')) AS sel FROM c
)
SELECT s.order_guid, s.business_date, vm.venue,
       sel ->> 'guid'                       AS selection_guid,
       sel ->> 'displayName'                AS item_name,
       sel -> 'item'          ->> 'guid'    AS item_guid,
       sel -> 'itemGroup'     ->> 'guid'    AS menu_group_guid,
       sel -> 'salesCategory' ->> 'guid'    AS sales_category_guid,
       CAST(sel ->> 'quantity'         AS DOUBLE) AS qty,
       CAST(sel ->> 'preDiscountPrice' AS DOUBLE) AS gross_sales,   -- before discounts
       CAST(sel ->> 'price'            AS DOUBLE) AS net_sales,     -- after item discounts, before tax
       CAST(sel ->> 'tax'              AS DOUBLE) AS tax
FROM s
JOIN base.base_venue_map vm ON vm.toast_restaurant_name = s.toast_restaurant_name
WHERE COALESCE(CAST(chk ->> 'voided'  AS BOOLEAN), false) = false
  AND COALESCE(CAST(chk ->> 'deleted' AS BOOLEAN), false) = false
  AND COALESCE(CAST(sel ->> 'voided'  AS BOOLEAN), false) = false;
