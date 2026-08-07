-- ============================================================
-- GA4 Product Analytics
-- STEP 5: Acquisition Channel and 30-Day Customer Behavior
--
-- Dataset:
-- Google Merchandise Store GA4 public sample
--
-- Analysis period:
-- 2020-11-01 to 2021-01-31
--
-- Acquisition definition:
-- User's first_visit event and associated first-user
-- traffic source / medium.
--
-- Observation window:
-- 30 days after each user's first_visit.
--
-- Eligible users:
-- first_visit_date <= 2021-01-01 so that every included user
-- has a complete 30-day observation window.
--
-- Purchase conversion:
-- At least one GA4 purchase event within 30 days.
--
-- Repeat purchaser:
-- At least two distinct valid transaction IDs within 30 days.
--
-- Revenue:
-- Observed non-NULL purchase_revenue within 30 days.
-- This is not full customer lifetime value.
-- ============================================================


-- ============================================================
-- 1. Review cleaned acquisition-channel distribution
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date,

    ARRAY_AGG(
      IFNULL(traffic_source.source, '(unknown)')
      ORDER BY event_timestamp
      LIMIT 1
    )[OFFSET(0)] AS source,

    ARRAY_AGG(
      IFNULL(traffic_source.medium, '(unknown)')
      ORDER BY event_timestamp
      LIMIT 1
    )[OFFSET(0)] AS medium

  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL

  GROUP BY
    user_pseudo_id
),

eligible_users AS (

  SELECT
    user_pseudo_id,
    first_visit_date,
    source,
    medium,

    CASE
      WHEN source IN ('<Other>', '(data deleted)')
        OR medium IN ('<Other>', '(data deleted)')
        THEN 'Obfuscated / Other'

      WHEN source = 'google'
        AND medium = 'organic'
        THEN 'Google Organic'

      WHEN source = '(direct)'
        AND medium = '(none)'
        THEN 'Direct'

      WHEN source = 'google'
        AND medium = 'cpc'
        THEN 'Google CPC'

      WHEN medium = 'referral'
        THEN 'Referral'

      WHEN medium = 'organic'
        THEN 'Other Organic'

      ELSE 'Other'
    END AS channel

  FROM
    first_visits

  WHERE
    first_visit_date <= DATE '2021-01-01'
)

SELECT
  channel,
  COUNT(*) AS acquired_users
FROM
  eligible_users
GROUP BY
  channel
ORDER BY
  acquired_users DESC;


-- ============================================================
-- 2. Validate user-level 30-day purchase behavior
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date,

    ARRAY_AGG(
      IFNULL(traffic_source.source, '(unknown)')
      ORDER BY event_timestamp
      LIMIT 1
    )[OFFSET(0)] AS source,

    ARRAY_AGG(
      IFNULL(traffic_source.medium, '(unknown)')
      ORDER BY event_timestamp
      LIMIT 1
    )[OFFSET(0)] AS medium

  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL

  GROUP BY
    user_pseudo_id
),

eligible_users AS (

  SELECT
    user_pseudo_id,
    first_visit_date,

    CASE
      WHEN source IN ('<Other>', '(data deleted)')
        OR medium IN ('<Other>', '(data deleted)')
        THEN 'Obfuscated / Other'

      WHEN source = 'google'
        AND medium = 'organic'
        THEN 'Google Organic'

      WHEN source = '(direct)'
        AND medium = '(none)'
        THEN 'Direct'

      WHEN source = 'google'
        AND medium = 'cpc'
        THEN 'Google CPC'

      WHEN medium = 'referral'
        THEN 'Referral'

      WHEN medium = 'organic'
        THEN 'Other Organic'

      ELSE 'Other'
    END AS channel

  FROM
    first_visits

  WHERE
    first_visit_date <= DATE '2021-01-01'
),

purchase_events AS (

  SELECT
    user_pseudo_id,
    PARSE_DATE('%Y%m%d', event_date) AS purchase_date,
    ecommerce.transaction_id AS transaction_id,
    ecommerce.purchase_revenue AS purchase_revenue

  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase'
    AND user_pseudo_id IS NOT NULL
),

user_purchase_summary AS (

  SELECT
    u.user_pseudo_id,
    u.channel,

    COUNTIF(
      p.user_pseudo_id IS NOT NULL
    ) AS purchase_events_30d,

    COUNT(
      DISTINCT CASE
        WHEN p.transaction_id IS NOT NULL
          AND p.transaction_id != '(not set)'
        THEN p.transaction_id
      END
    ) AS valid_transactions_30d,

    COUNTIF(
      p.purchase_revenue IS NOT NULL
    ) AS revenue_available_events_30d,

    COUNTIF(
      p.user_pseudo_id IS NOT NULL
      AND p.purchase_revenue IS NULL
    ) AS revenue_missing_events_30d,

    COALESCE(
      SUM(p.purchase_revenue),
      0
    ) AS observed_revenue_30d

  FROM
    eligible_users u

  LEFT JOIN
    purchase_events p

  ON
    u.user_pseudo_id = p.user_pseudo_id
    AND p.purchase_date BETWEEN
      u.first_visit_date
      AND DATE_ADD(u.first_visit_date, INTERVAL 30 DAY)

  GROUP BY
    u.user_pseudo_id,
    u.channel
)

SELECT
  *
FROM
  user_purchase_summary
ORDER BY
  purchase_events_30d DESC
LIMIT 100;


-- ============================================================
-- 3. Final 30-day acquisition performance table
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date,

    ARRAY_AGG(
      IFNULL(traffic_source.source, '(unknown)')
      ORDER BY event_timestamp
      LIMIT 1
    )[OFFSET(0)] AS source,

    ARRAY_AGG(
      IFNULL(traffic_source.medium, '(unknown)')
      ORDER BY event_timestamp
      LIMIT 1
    )[OFFSET(0)] AS medium

  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL

  GROUP BY
    user_pseudo_id
),

eligible_users AS (

  SELECT
    user_pseudo_id,
    first_visit_date,

    CASE
      WHEN source IN ('<Other>', '(data deleted)')
        OR medium IN ('<Other>', '(data deleted)')
        THEN 'Obfuscated / Other'

      WHEN source = 'google'
        AND medium = 'organic'
        THEN 'Google Organic'

      WHEN source = '(direct)'
        AND medium = '(none)'
        THEN 'Direct'

      WHEN source = 'google'
        AND medium = 'cpc'
        THEN 'Google CPC'

      WHEN medium = 'referral'
        THEN 'Referral'

      WHEN medium = 'organic'
        THEN 'Other Organic'

      ELSE 'Other'
    END AS channel

  FROM
    first_visits

  WHERE
    first_visit_date <= DATE '2021-01-01'
),

purchase_events AS (

  SELECT
    user_pseudo_id,
    PARSE_DATE('%Y%m%d', event_date) AS purchase_date,
    ecommerce.transaction_id AS transaction_id,
    ecommerce.purchase_revenue AS purchase_revenue

  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase'
    AND user_pseudo_id IS NOT NULL
),

user_purchase_summary AS (

  SELECT
    u.user_pseudo_id,
    u.channel,

    COUNTIF(
      p.user_pseudo_id IS NOT NULL
    ) AS purchase_events_30d,

    COUNT(
      DISTINCT CASE
        WHEN p.transaction_id IS NOT NULL
          AND p.transaction_id != '(not set)'
        THEN p.transaction_id
      END
    ) AS valid_transactions_30d,

    COUNTIF(
      p.purchase_revenue IS NOT NULL
    ) AS revenue_available_events_30d,

    COUNTIF(
      p.user_pseudo_id IS NOT NULL
      AND p.purchase_revenue IS NULL
    ) AS revenue_missing_events_30d,

    COALESCE(
      SUM(p.purchase_revenue),
      0
    ) AS observed_revenue_30d

  FROM
    eligible_users u

  LEFT JOIN
    purchase_events p

  ON
    u.user_pseudo_id = p.user_pseudo_id
    AND p.purchase_date BETWEEN
      u.first_visit_date
      AND DATE_ADD(u.first_visit_date, INTERVAL 30 DAY)

  GROUP BY
    u.user_pseudo_id,
    u.channel
)

SELECT
  channel,

  COUNT(*) AS acquired_users,

  COUNTIF(
    purchase_events_30d >= 1
  ) AS purchasers_30d,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(purchase_events_30d >= 1),
      COUNT(*)
    ) * 100,
    2
  ) AS purchase_conversion_30d_pct,

  COUNTIF(
    valid_transactions_30d >= 1
  ) AS valid_purchasers_30d,

  COUNTIF(
    valid_transactions_30d >= 2
  ) AS repeat_purchasers_30d,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(valid_transactions_30d >= 2),
      COUNTIF(valid_transactions_30d >= 1)
    ) * 100,
    2
  ) AS repeat_purchase_rate_30d_pct,

  SUM(
    valid_transactions_30d
  ) AS valid_transactions_30d,

  SUM(
    revenue_available_events_30d
  ) AS revenue_available_events_30d,

  SUM(
    revenue_missing_events_30d
  ) AS revenue_missing_events_30d,

  ROUND(
    SAFE_DIVIDE(
      SUM(revenue_missing_events_30d),
      SUM(revenue_available_events_30d)
        + SUM(revenue_missing_events_30d)
    ) * 100,
    2
  ) AS revenue_missing_pct,

  ROUND(
    SUM(observed_revenue_30d),
    2
  ) AS observed_revenue_30d,

  ROUND(
    SAFE_DIVIDE(
      SUM(observed_revenue_30d),
      COUNT(*)
    ),
    2
  ) AS observed_revenue_per_acquired_user_30d

FROM
  user_purchase_summary

GROUP BY
  channel

ORDER BY
  acquired_users DESC;