-- BASE: raw copy of the Toast dump, nothing changed.
CREATE OR REPLACE TABLE base.base_toast_orders AS
SELECT * FROM pg.public.toast_orders_warehouse_redacted;
