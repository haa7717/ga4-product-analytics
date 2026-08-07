-- ============================================================
-- GA4 Product Analytics
-- STEP 4: Cohort Retention Analysis
--
-- Dataset:
-- Google Merchandise Store GA4 public sample
--
-- Analysis period:
-- 2020-11-01 to 2021-01-31
--
-- Cohort definition:
-- Week of the user's first_visit event.
--
-- Retention definition:
-- A user is retained in a given week if the same user_pseudo_id
-- generates at least one GA4 event during that week.
--
-- Week 0:
-- User's first-visit week.
-- ============================================================


-- ============================================================
-- 1. Count first_visit events and users
-- ============================================================

SELECT
  COUNT(*) AS first_visit_events,
  COUNT(DISTINCT user_pseudo_id) AS first_visit_users
FROM
  `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'first_visit'
  AND user_pseudo_id IS NOT NULL;


-- ============================================================
-- 2. Count users by acquisition cohort week
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL
  GROUP BY
    user_pseudo_id

)

SELECT
  DATE_TRUNC(first_visit_date, WEEK(MONDAY)) AS cohort_week,
  COUNT(*) AS cohort_users
FROM
  first_visits
GROUP BY
  cohort_week
ORDER BY
  cohort_week;


-- ============================================================
-- 3. Validate user activity week and week number
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL
  GROUP BY
    user_pseudo_id

),

cohorts AS (

  SELECT
    user_pseudo_id,
    DATE_TRUNC(
      first_visit_date,
      WEEK(MONDAY)
    ) AS cohort_week
  FROM
    first_visits

),

weekly_activity AS (

  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(
      PARSE_DATE('%Y%m%d', event_date),
      WEEK(MONDAY)
    ) AS activity_week
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND user_pseudo_id IS NOT NULL

)

SELECT
  c.user_pseudo_id,
  c.cohort_week,
  a.activity_week,
  DATE_DIFF(
    a.activity_week,
    c.cohort_week,
    WEEK
  ) AS week_number
FROM
  cohorts c
JOIN
  weekly_activity a
USING
  (user_pseudo_id)
WHERE
  a.activity_week >= c.cohort_week
ORDER BY
  c.user_pseudo_id,
  week_number
LIMIT 200;


-- ============================================================
-- 4. Cohort retention in long-table format
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL
  GROUP BY
    user_pseudo_id

),

cohorts AS (

  SELECT
    user_pseudo_id,
    DATE_TRUNC(
      first_visit_date,
      WEEK(MONDAY)
    ) AS cohort_week
  FROM
    first_visits

),

cohort_sizes AS (

  SELECT
    cohort_week,
    COUNT(DISTINCT user_pseudo_id) AS cohort_size
  FROM
    cohorts
  GROUP BY
    cohort_week

),

weekly_activity AS (

  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(
      PARSE_DATE('%Y%m%d', event_date),
      WEEK(MONDAY)
    ) AS activity_week
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND user_pseudo_id IS NOT NULL

),

cohort_activity AS (

  SELECT
    c.user_pseudo_id,
    c.cohort_week,
    DATE_DIFF(
      a.activity_week,
      c.cohort_week,
      WEEK
    ) AS week_number
  FROM
    cohorts c
  JOIN
    weekly_activity a
  USING
    (user_pseudo_id)
  WHERE
    a.activity_week >= c.cohort_week

),

retained_users AS (

  SELECT
    cohort_week,
    week_number,
    COUNT(DISTINCT user_pseudo_id) AS retained_users
  FROM
    cohort_activity
  WHERE
    week_number BETWEEN 0 AND 8
  GROUP BY
    cohort_week,
    week_number

)

SELECT
  r.cohort_week,
  r.week_number,
  s.cohort_size,
  r.retained_users,
  ROUND(
    SAFE_DIVIDE(
      r.retained_users,
      s.cohort_size
    ) * 100,
    2
  ) AS retention_pct
FROM
  retained_users r
JOIN
  cohort_sizes s
USING
  (cohort_week)
ORDER BY
  cohort_week,
  week_number;


-- ============================================================
-- 5. Final cohort retention matrix
--
-- The first partial cohort beginning 2020-10-26 is excluded
-- because the dataset starts on Sunday, 2020-11-01.
--
-- Future weeks that cannot yet be observed remain NULL rather
-- than being treated as 0% retention.
-- ============================================================

WITH first_visits AS (

  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_visit_date
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
    AND user_pseudo_id IS NOT NULL
  GROUP BY
    user_pseudo_id

),

cohorts AS (

  SELECT
    user_pseudo_id,
    DATE_TRUNC(first_visit_date, WEEK(MONDAY)) AS cohort_week
  FROM
    first_visits

),

cohort_sizes AS (

  SELECT
    cohort_week,
    COUNT(*) AS cohort_size
  FROM
    cohorts
  GROUP BY
    cohort_week

),

weekly_activity AS (

  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(
      PARSE_DATE('%Y%m%d', event_date),
      WEEK(MONDAY)
    ) AS activity_week
  FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND user_pseudo_id IS NOT NULL

),

retention AS (

  SELECT
    c.cohort_week,
    DATE_DIFF(
      a.activity_week,
      c.cohort_week,
      WEEK
    ) AS week_number,
    COUNT(DISTINCT c.user_pseudo_id) AS retained_users
  FROM
    cohorts c
  JOIN
    weekly_activity a
  USING
    (user_pseudo_id)
  WHERE
    a.activity_week >= c.cohort_week
  GROUP BY
    c.cohort_week,
    week_number

),

rates AS (

  SELECT
    r.cohort_week,
    r.week_number,
    ROUND(
      SAFE_DIVIDE(
        r.retained_users,
        s.cohort_size
      ) * 100,
      2
    ) AS retention_pct
  FROM
    retention r
  JOIN
    cohort_sizes s
  USING
    (cohort_week)
  WHERE
    r.week_number BETWEEN 0 AND 8

)

SELECT
  cohort_week,
  MAX(IF(week_number = 0, retention_pct, NULL)) AS week_0,
  MAX(IF(week_number = 1, retention_pct, NULL)) AS week_1,
  MAX(IF(week_number = 2, retention_pct, NULL)) AS week_2,
  MAX(IF(week_number = 3, retention_pct, NULL)) AS week_3,
  MAX(IF(week_number = 4, retention_pct, NULL)) AS week_4,
  MAX(IF(week_number = 5, retention_pct, NULL)) AS week_5,
  MAX(IF(week_number = 6, retention_pct, NULL)) AS week_6,
  MAX(IF(week_number = 7, retention_pct, NULL)) AS week_7,
  MAX(IF(week_number = 8, retention_pct, NULL)) AS week_8
FROM
  rates
WHERE
  cohort_week >= DATE '2020-11-02'
GROUP BY
  cohort_week
ORDER BY
  cohort_week;