-- ============================================================
-- STEP 3: Sequential Funnel Analysis
-- ============================================================

-- 1. Sequential funnel user counts

WITH base_events AS (

  SELECT
    user_pseudo_id,
    event_name,
    event_timestamp
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND user_pseudo_id IS NOT NULL
    AND event_name IN (
      'view_item',
      'add_to_cart',
      'begin_checkout',
      'purchase'
    )

),

view_stage AS (

  SELECT
    user_pseudo_id,
    MIN(event_timestamp) AS view_ts
  FROM
    base_events
  WHERE
    event_name = 'view_item'
  GROUP BY
    user_pseudo_id

),

cart_stage AS (

  SELECT
    v.user_pseudo_id,
    v.view_ts,
    MIN(e.event_timestamp) AS cart_ts
  FROM
    view_stage v
  LEFT JOIN
    base_events e
  ON
    v.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'add_to_cart'
    AND e.event_timestamp > v.view_ts
  GROUP BY
    v.user_pseudo_id,
    v.view_ts

),

checkout_stage AS (

  SELECT
    c.user_pseudo_id,
    c.view_ts,
    c.cart_ts,
    MIN(e.event_timestamp) AS checkout_ts
  FROM
    cart_stage c
  LEFT JOIN
    base_events e
  ON
    c.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'begin_checkout'
    AND e.event_timestamp > c.cart_ts
  GROUP BY
    c.user_pseudo_id,
    c.view_ts,
    c.cart_ts

),

purchase_stage AS (

  SELECT
    ch.user_pseudo_id,
    ch.view_ts,
    ch.cart_ts,
    ch.checkout_ts,
    MIN(e.event_timestamp) AS purchase_ts
  FROM
    checkout_stage ch
  LEFT JOIN
    base_events e
  ON
    ch.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'purchase'
    AND e.event_timestamp > ch.checkout_ts
  GROUP BY
    ch.user_pseudo_id,
    ch.view_ts,
    ch.cart_ts,
    ch.checkout_ts

)

SELECT
  COUNT(*) AS view_item_users,
  COUNTIF(cart_ts IS NOT NULL) AS add_to_cart_users,
  COUNTIF(checkout_ts IS NOT NULL) AS begin_checkout_users,
  COUNTIF(purchase_ts IS NOT NULL) AS purchase_users
FROM
  purchase_stage;


-- 2. Funnel conversion rates

WITH base_events AS (

  SELECT
    user_pseudo_id,
    event_name,
    event_timestamp
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND user_pseudo_id IS NOT NULL
    AND event_name IN (
      'view_item',
      'add_to_cart',
      'begin_checkout',
      'purchase'
    )

),

view_stage AS (

  SELECT
    user_pseudo_id,
    MIN(event_timestamp) AS view_ts
  FROM
    base_events
  WHERE
    event_name = 'view_item'
  GROUP BY
    user_pseudo_id

),

cart_stage AS (

  SELECT
    v.user_pseudo_id,
    v.view_ts,
    MIN(e.event_timestamp) AS cart_ts
  FROM
    view_stage v
  LEFT JOIN
    base_events e
  ON
    v.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'add_to_cart'
    AND e.event_timestamp > v.view_ts
  GROUP BY
    v.user_pseudo_id,
    v.view_ts

),

checkout_stage AS (

  SELECT
    c.user_pseudo_id,
    c.view_ts,
    c.cart_ts,
    MIN(e.event_timestamp) AS checkout_ts
  FROM
    cart_stage c
  LEFT JOIN
    base_events e
  ON
    c.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'begin_checkout'
    AND e.event_timestamp > c.cart_ts
  GROUP BY
    c.user_pseudo_id,
    c.view_ts,
    c.cart_ts

),

purchase_stage AS (

  SELECT
    ch.user_pseudo_id,
    ch.view_ts,
    ch.cart_ts,
    ch.checkout_ts,
    MIN(e.event_timestamp) AS purchase_ts
  FROM
    checkout_stage ch
  LEFT JOIN
    base_events e
  ON
    ch.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'purchase'
    AND e.event_timestamp > ch.checkout_ts
  GROUP BY
    ch.user_pseudo_id,
    ch.view_ts,
    ch.cart_ts,
    ch.checkout_ts

),

funnel_counts AS (

  SELECT
    COUNT(*) AS view_users,
    COUNTIF(cart_ts IS NOT NULL) AS cart_users,
    COUNTIF(checkout_ts IS NOT NULL) AS checkout_users,
    COUNTIF(purchase_ts IS NOT NULL) AS purchase_users
  FROM
    purchase_stage

),

funnel_table AS (

  SELECT
    1 AS stage_order,
    'view_item' AS stage,
    view_users AS users,
    100.00 AS step_conversion_pct,
    100.00 AS overall_conversion_pct
  FROM funnel_counts

  UNION ALL

  SELECT
    2,
    'add_to_cart',
    cart_users,
    ROUND(SAFE_DIVIDE(cart_users, view_users) * 100, 2),
    ROUND(SAFE_DIVIDE(cart_users, view_users) * 100, 2)
  FROM funnel_counts

  UNION ALL

  SELECT
    3,
    'begin_checkout',
    checkout_users,
    ROUND(SAFE_DIVIDE(checkout_users, cart_users) * 100, 2),
    ROUND(SAFE_DIVIDE(checkout_users, view_users) * 100, 2)
  FROM funnel_counts

  UNION ALL

  SELECT
    4,
    'purchase',
    purchase_users,
    ROUND(SAFE_DIVIDE(purchase_users, checkout_users) * 100, 2),
    ROUND(SAFE_DIVIDE(purchase_users, view_users) * 100, 2)
  FROM funnel_counts

)

SELECT
  stage,
  users,
  step_conversion_pct,
  overall_conversion_pct
FROM
  funnel_table
ORDER BY
  stage_order;


-- 3. Validate completed funnel users

WITH base_events AS (

  SELECT
    user_pseudo_id,
    event_name,
    event_timestamp
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND user_pseudo_id IS NOT NULL
    AND event_name IN (
      'view_item',
      'add_to_cart',
      'begin_checkout',
      'purchase'
    )

),

view_stage AS (

  SELECT
    user_pseudo_id,
    MIN(event_timestamp) AS view_ts
  FROM base_events
  WHERE event_name = 'view_item'
  GROUP BY user_pseudo_id

),

cart_stage AS (

  SELECT
    v.user_pseudo_id,
    v.view_ts,
    MIN(e.event_timestamp) AS cart_ts
  FROM view_stage v
  LEFT JOIN base_events e
    ON v.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'add_to_cart'
    AND e.event_timestamp > v.view_ts
  GROUP BY
    v.user_pseudo_id,
    v.view_ts

),

checkout_stage AS (

  SELECT
    c.user_pseudo_id,
    c.view_ts,
    c.cart_ts,
    MIN(e.event_timestamp) AS checkout_ts
  FROM cart_stage c
  LEFT JOIN base_events e
    ON c.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'begin_checkout'
    AND e.event_timestamp > c.cart_ts
  GROUP BY
    c.user_pseudo_id,
    c.view_ts,
    c.cart_ts

),

purchase_stage AS (

  SELECT
    ch.user_pseudo_id,
    ch.view_ts,
    ch.cart_ts,
    ch.checkout_ts,
    MIN(e.event_timestamp) AS purchase_ts
  FROM checkout_stage ch
  LEFT JOIN base_events e
    ON ch.user_pseudo_id = e.user_pseudo_id
    AND e.event_name = 'purchase'
    AND e.event_timestamp > ch.checkout_ts
  GROUP BY
    ch.user_pseudo_id,
    ch.view_ts,
    ch.cart_ts,
    ch.checkout_ts

),

sample_users AS (

  SELECT
    user_pseudo_id
  FROM
    purchase_stage
  WHERE
    purchase_ts IS NOT NULL
  LIMIT 5

)

SELECT
  e.user_pseudo_id,
  TIMESTAMP_MICROS(e.event_timestamp) AS event_time,
  e.event_name
FROM
  base_events e
JOIN
  sample_users s
USING
  (user_pseudo_id)
ORDER BY
  e.user_pseudo_id,
  e.event_timestamp;