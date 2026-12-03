-- DIM: one row per venue with its F&B % of revenue = Food % + LBW % (same formula as the client's workbook).
-- Venues missing in the client's table (Nashville) get the average of the others and are marked as an assumption.
CREATE OR REPLACE TABLE dim.dim_venue AS
WITH x AS (SELECT venue, food + lbw AS fb_pct FROM base.base_category_mix)
SELECT m.venue, m.toast_restaurant_name,
       COALESCE(x.fb_pct, (SELECT avg(fb_pct) FROM x))  AS fb_pct,
       CASE WHEN x.venue IS NULL THEN 'ASSUMPTION: average of the venues in the client''s table'
            ELSE 'Food + LBW from category_mix' END      AS fb_pct_source
FROM base.base_venue_map m
LEFT JOIN x ON x.venue = m.venue;
