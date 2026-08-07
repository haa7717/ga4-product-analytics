# STEP 2 - Data Exploration

## Dataset

bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*

## Total Events

- Total events: 4,295,584

## Date Range

- Min date: 2020-11-01
- Max date: 2021-01-31

## Unique Users

- Unique users: 270,154

## Funnel Event Users

- view_item: 61,252
- add_to_cart: 12,545
- begin_checkout: 9,715
- purchase: 4,419

## Key Fields Reviewed

- event_date
- event_timestamp
- event_name
- user_pseudo_id
- traffic_source.source
- traffic_source.medium
- ecommerce.transaction_id
- ecommerce.purchase_revenue

## Initial Observations

- The dataset contains 270,154 unique users during the observed period.
- 61,252 users generated at least one view_item event.
- 12,545 users generated at least one add_to_cart event.
- 9,715 users generated at least one begin_checkout event.
- 4,419 users generated at least one purchase event.
- A substantial reduction in users is visible between view_item and add_to_cart.
- These counts are event-level unique-user counts and do not yet represent a sequential purchase funnel.

## Acquisition Source / Medium

Top observed source / medium combinations include:

- google / organic: 103,487 users
- (direct) / (none): 75,951 users
- <Other> / <Other>: 51,037 users
- <Other> / referral: 32,880 users
- shop.googlemerchandisestore... / referral: 26,065 users
- (data deleted) / (data deleted): 17,948 users
- google / cpc: 15,527 users
- <Other> / organic: 10,095 users

The dataset contains placeholder and obfuscated acquisition values such as
<Other> and (data deleted). These categories should be treated carefully
when comparing acquisition performance.

## Repeat Purchase

An initial user-level purchase-frequency query produced users with between
1 and 9 distinct recorded transaction IDs.

However, inspection of raw purchase events revealed placeholder transaction
IDs such as "(not set)" and NULL purchase revenue values.

Therefore, repeat-purchase metrics will not be finalized until transaction
ID and revenue data quality are validated.

## Data Limitations

- The dataset covers only 2020-11-01 to 2021-01-31.
- The data are an obfuscated public GA4 sample dataset.
- Event-level user counts do not by themselves prove that users completed funnel steps in sequence.