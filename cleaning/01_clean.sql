-- 01_clean.sql : builds clean_orders and quarantine from the raw import.
-- Expects a table raw(order_id, customer_id, store_code, city, order_date,
-- order_value, status, delivery_date, rating), every column TEXT, loaded from
-- orders_raw.csv as UTF-8 (see README run order). Works in SQLite 3.25+.
-- Run it on a scratch database, not on ops.db.

DROP TABLE IF EXISTS s1; DROP TABLE IF EXISTS s2;
DROP TABLE IF EXISTS quarantine; DROP TABLE IF EXISTS clean_orders;

-- Step 1: duplicates. A repeated order_id keeps its first row.
CREATE TABLE s1 AS
SELECT * FROM (
  SELECT rowid AS raw_row, *,
         ROW_NUMBER() OVER (PARTITION BY TRIM(order_id) ORDER BY rowid) AS rn
  FROM raw)
WHERE rn = 1;

-- Step 2: type conversion. Every fix is one expression.
CREATE TABLE s2 AS
SELECT raw_row,
  CAST(TRIM(order_id) AS INTEGER) AS order_id,
  CASE WHEN TRIM(customer_id) = '' THEN NULL ELSE CAST(TRIM(customer_id) AS INTEGER) END AS customer_id,
  TRIM(store_code) AS store_code,
  TRIM(city) AS city_trimmed,
  -- dates: YYYY-MM-DD stays, DD/MM/YYYY and DD-Mon-YYYY are rebuilt
  CASE WHEN TRIM(order_date) GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' THEN TRIM(order_date)
       WHEN TRIM(order_date) GLOB '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            THEN substr(TRIM(order_date),7,4)||'-'||substr(TRIM(order_date),4,2)||'-'||substr(TRIM(order_date),1,2)
       WHEN TRIM(order_date) GLOB '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            THEN substr(TRIM(order_date),8,4)||'-'||printf('%02d',(instr('JanFebMarAprMayJunJulAugSepOctNovDec',substr(TRIM(order_date),4,3))+2)/3)||'-'||substr(TRIM(order_date),1,2)
       END AS order_date,
  -- value: strip the rupee sign, commas and spaces, then convert
  REPLACE(REPLACE(REPLACE(TRIM(order_value),'₹',''),',',''),' ','') AS value_text,
  -- status: trim, lower case, canceled becomes cancelled
  CASE WHEN LOWER(TRIM(status)) IN ('canceled','cancelled') THEN 'cancelled'
       WHEN LOWER(TRIM(status)) = 'delivered' THEN 'delivered'
       ELSE 'UNKNOWN: ' || status END AS status,
  CASE WHEN TRIM(delivery_date) = '' THEN NULL
       WHEN TRIM(delivery_date) GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' THEN TRIM(delivery_date)
       WHEN TRIM(delivery_date) GLOB '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            THEN substr(TRIM(delivery_date),7,4)||'-'||substr(TRIM(delivery_date),4,2)||'-'||substr(TRIM(delivery_date),1,2)
       WHEN TRIM(delivery_date) GLOB '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            THEN substr(TRIM(delivery_date),8,4)||'-'||printf('%02d',(instr('JanFebMarAprMayJunJulAugSepOctNovDec',substr(TRIM(delivery_date),4,3))+2)/3)||'-'||substr(TRIM(delivery_date),1,2)
       END AS delivery_date,
  -- rating: outside 1 to 5 or blank becomes NULL
  CASE WHEN TRIM(rating) IN ('1','2','3','4','5') THEN CAST(TRIM(rating) AS INTEGER) END AS rating,
  TRIM(rating) AS rating_text
FROM s1;

-- Step 3: quarantine. Blank, negative or above 100,000 order value.
CREATE TABLE quarantine AS
SELECT order_id, store_code, order_date, value_text AS order_value_text,
       CASE WHEN value_text = '' THEN 'blank'
            WHEN CAST(value_text AS REAL) < 0 THEN 'negative'
            ELSE 'above 100000' END AS reason
FROM s2
WHERE value_text = '' OR CAST(value_text AS REAL) < 0 OR CAST(value_text AS REAL) > 100000;

-- Step 4: clean orders. City comes from the store, so one spelling per city.
CREATE TABLE clean_orders AS
SELECT s2.order_id, s2.customer_id, s2.store_code,
       st.city AS city,
       s2.order_date, CAST(s2.value_text AS INTEGER) AS order_value,
       s2.status, s2.delivery_date, s2.rating
FROM s2
LEFT JOIN stores st ON st.store_code = s2.store_code
WHERE s2.value_text <> ''
  AND CAST(s2.value_text AS REAL) BETWEEN 0 AND 100000;
