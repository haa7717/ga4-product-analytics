-- ============================================================
-- GA4 Product Analytics
-- STEP 2: Data Exploration
-- Dataset: Google Merchandise Store GA4 public sample
-- Analysis period: 2020-11-01 to 2021-01-31
-- ============================================================


-- 1. Total event count

SELECT
  COUNT(*) AS total_events
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';


-- 2. Dataset date range

SELECT
  MIN(PARSE_DATE('%Y%m%d', event_date)) AS min_date,
  MAX(PARSE_DATE('%Y%m%d', event_date)) AS max_date
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';


-- 3. Event types and event counts

SELECT
  event_name,
  COUNT(*) AS event_count
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
  event_name
ORDER BY
  event_count DESC;


-- 4. Total unique users

SELECT
  COUNT(DISTINCT user_pseudo_id) AS unique_users
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';


-- 5. Unique users by key funnel event

SELECT
  event_name,
  COUNT(DISTINCT user_pseudo_id) AS unique_users
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name IN (
    'view_item',
    'add_to_cart',
    'begin_checkout',
    'purchase'
  )
GROUP BY
  event_name
ORDER BY
  unique_users DESC;


-- 6. Raw event-level sample

SELECT
  event_date,
  TIMESTAMP_MICROS(event_timestamp) AS event_time,
  event_name,
  user_pseudo_id,
  traffic_source.source AS source,
  traffic_source.medium AS medium
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
LIMIT 100;


-- 7. Purchase-event sample

SELECT
  event_date,
  TIMESTAMP_MICROS(event_timestamp) AS event_time,
  user_pseudo_id,
  ecommerce.transaction_id AS transaction_id,
  ecommerce.purchase_revenue AS purchase_revenue
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
LIMIT 100;


-- 8. Acquisition source / medium

SELECT
  traffic_source.source AS source,
  traffic_source.medium AS medium,
  COUNT(DISTINCT user_pseudo_id) AS unique_users
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
  source,
  medium
ORDER BY
  unique_users DESC
LIMIT 30;


-- 9. Validate transaction ID quality

SELECT
  CASE
    WHEN ecommerce.transaction_id IS NULL THEN 'NULL'
    WHEN ecommerce.transaction_id = '(not set)' THEN '(not set)'
    ELSE 'valid'
  END AS transaction_id_status,
  COUNT(*) AS purchase_events,
  COUNT(DISTINCT user_pseudo_id) AS users
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
GROUP BY
  transaction_id_status
ORDER BY
  purchase_events DESC;


-- 10. Validate purchase revenue availability

SELECT
  COUNT(*) AS purchase_events,
  COUNTIF(ecommerce.purchase_revenue IS NOT NULL) AS revenue_available_events,
  COUNTIF(ecommerce.purchase_revenue IS NULL) AS revenue_missing_events
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase';


-- 11. Purchase frequency using valid transaction IDs only

WITH user_purchases AS (
  SELECT
    user_pseudo_id,
    COUNT(DISTINCT ecommerce.transaction_id) AS purchase_count
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase'
    AND ecommerce.transaction_id IS NOT NULL
    AND ecommerce.transaction_id != '(not set)'
  GROUP BY
    user_pseudo_id
)

SELECT
  purchase_count,
  COUNT(*) AS users
FROM
  user_purchases
WHERE
  purchase_count > 0
GROUP BY
  purchase_count
ORDER BY
  purchase_count;