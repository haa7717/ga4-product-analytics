# GA4 Product Analytics: Funnel, Cohort Retention, and Acquisition Analysis

A product analytics project using the public Google Merchandise Store GA4 BigQuery sample dataset.

The project analyzes three core questions:

1. Where do users drop off in the purchase funnel?
2. How does user retention change after the first visit?
3. How do acquisition channels differ in 30-day purchase behavior and observed customer value?

The analysis uses BigQuery SQL for event-level transformation and metric construction, followed by Python for validation and visualization.

---

## 1. Project Overview

### Dataset

Google Merchandise Store GA4 public sample dataset:

`bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

### Observation Period

2020-11-01 to 2021-01-31

### Tools

- Google BigQuery
- SQL
- Python
- pandas
- NumPy
- matplotlib
- Google Colab

### Core Metrics

- Sequential funnel conversion
- Funnel drop-off
- Weekly cohort retention
- 30-day purchase conversion
- Repeat purchase rate
- Observed 30-day revenue per acquired user

---

## 2. Dataset Exploration

The analyzed period contains:

- 4,295,584 total GA4 events
- 270,154 unique `user_pseudo_id` values

Initial funnel-event user counts were:

| Event | Unique Users |
|---|---:|
| view_item | 61,252 |
| add_to_cart | 12,545 |
| begin_checkout | 9,715 |
| purchase | 4,419 |

These are independent event-level user counts and do not represent a sequential funnel.

For the funnel analysis, users were therefore required to progress through events in timestamp order.

---

## 3. Sequential Purchase Funnel

The funnel is defined as:

`view_item → add_to_cart → begin_checkout → purchase`

A user advances to the next stage only if the subsequent event occurs after the preceding funnel event.

The funnel is calculated at the user level across the observed period and is not restricted to a single session.

### Funnel Results

| Stage | Users | Step Conversion | Overall Conversion |
|---|---:|---:|---:|
| View Item | 61,252 | 100.00% | 100.00% |
| Add to Cart | 12,052 | 19.68% | 19.68% |
| Begin Checkout | 4,909 | 40.73% | 8.01% |
| Purchase | 2,833 | 57.71% | 4.63% |

### Drop-off

| Transition | Drop-off Users | Drop-off Rate |
|---|---:|---:|
| View Item → Add to Cart | 49,200 | 80.32% |
| Add to Cart → Begin Checkout | 7,143 | 59.27% |
| Begin Checkout → Purchase | 2,076 | 42.29% |

### Key Finding

The largest observed funnel bottleneck occurs between `view_item` and `add_to_cart`.

Only 19.68% of users who viewed an item subsequently reached the add-to-cart stage in the sequential funnel.

The analysis identifies the location of the largest behavioral drop-off but does not establish its cause.

Potential drivers such as product information, pricing, promotion, usability, or customer intent would require additional behavioral data or controlled experimentation.

![Sequential Purchase Funnel](figures/01_sequential_funnel.png)

---

## 4. Weekly Cohort Retention

Users are assigned to acquisition cohorts based on the week of their `first_visit` event.

Weeks begin on Monday.

A user is considered retained in a given week when the same `user_pseudo_id` generates at least one GA4 event during that week.

Week 0 represents the user's first-visit week.

The partial cohort beginning 2020-10-26 is excluded from the final comparison because the dataset begins on Sunday, 2020-11-01.

Future weeks that cannot yet be observed are kept as missing values rather than being interpreted as 0% retention.

### Key Findings

After excluding the partial first cohort:

- Week 1 retention generally ranges from approximately 2% to 6%.
- Retention declines substantially after the first acquisition week.
- Several November cohorts show higher Week 1 retention than the December cohorts in the observed sample.

The analysis is descriptive and does not establish why cohort behavior differs.

Potential explanations include acquisition mix, seasonality, promotions, product experience, or differences in user intent.

![Weekly Cohort Retention](figures/02_cohort_retention.png)

---

## 5. Acquisition Channel and 30-Day Customer Behavior

To compare acquisition channels fairly, each user is evaluated over the same 30-day period following the user's `first_visit`.

Only users whose first visit occurred on or before 2021-01-01 are included so that a complete 30-day observation window is available before the dataset ends.

This produces 170,413 eligible acquired users.

### Channel Definition

Acquisition channels are derived from GA4 traffic source and medium.

The identifiable channels analyzed include:

- Google Organic
- Direct
- Google CPC
- Referral

Obfuscated values such as `<Other>` and `(data deleted)` are retained separately in the underlying analysis but are excluded from the main identifiable-channel visual comparison.

### 30-Day Channel Performance

| Channel | Acquired Users | Purchase CVR | Repeat Purchase Rate | Observed Revenue / Acquired User |
|---|---:|---:|---:|---:|
| Google Organic | 59,875 | 1.59% | 10.20% | 1.38 |
| Direct | 40,532 | 1.50% | 11.50% | 1.22 |
| Google CPC | 9,403 | 1.66% | 10.45% | 1.64 |
| Referral | 8,485 | 1.37% | 9.71% | 1.37 |

### Purchase Conversion

Google CPC records the highest observed 30-day purchase conversion among the identifiable channels at 1.66%.

However, the observed differences are relatively narrow and should not be interpreted as evidence of causal channel superiority.

![Purchase Conversion by Acquisition Channel](figures/03_purchase_conversion_by_channel.png)

### Observed Revenue per Acquired User

Google CPC also records the highest observed 30-day revenue per acquired user at 1.64.

This does not imply that Google CPC is the most profitable or efficient acquisition channel because advertising-spend data are unavailable.

CAC and ROAS therefore cannot be calculated.

![Observed Revenue per Acquired User](figures/04_revenue_per_user_by_channel.png)

---

## 6. Purchase and Revenue Data Quality

The public sample contains incomplete purchase metadata.

For purchase-event analysis:

- A GA4 `purchase` event is used to determine whether a user reached the purchase stage.
- Repeat-purchase analysis uses only distinct valid transaction IDs.
- Transaction IDs that are NULL or `(not set)` are excluded from repeat-purchase calculations.
- Revenue analysis uses only observed non-NULL `purchase_revenue` values.

Revenue missing rates across the reported acquisition groups range from approximately 2.76% to 5.34%.

Because of these limitations, revenue metrics are described as **observed revenue**, not complete customer lifetime value.

---

## 7. Analysis Design Decisions

Several design decisions were made to avoid misleading comparisons.

### Sequential Funnel Instead of Independent Event Counts

Independent unique-user counts for each event do not demonstrate that the same user progressed through the funnel in order.

The funnel therefore requires timestamp-ordered progression.

### Equal 30-Day Acquisition Window

Comparing all activity through the end of the dataset would give earlier users longer observation periods.

The acquisition analysis therefore uses a consistent 30-day window after each user's first visit.

### Unobservable Retention Is Not Zero Retention

Later acquisition cohorts do not have enough future data to observe all retention weeks.

These values remain missing rather than being converted to zero.

### Valid Transactions for Repeat Purchase

Because some purchase events contain missing or placeholder transaction IDs, repeat purchase is calculated only from distinct valid transaction IDs.

---

## 8. Repository Structure

```text
ga4-product-analytics/
│
├── README.md
├── PROJECT_SPEC.md
│
├── data/
│   ├── funnel_summary.csv
│   ├── cohort_retention_matrix.csv
│   └── acquisition_30d_performance.csv
│
├── figures/
│   ├── 01_sequential_funnel.png
│   ├── 02_cohort_retention.png
│   ├── 03_purchase_conversion_by_channel.png
│   └── 04_revenue_per_user_by_channel.png
│
├── notebook/
│   └── visualization.ipynb
│
├── notes/
│   ├── step2_data_exploration.md
│   ├── step3_funnel_analysis.md
│   ├── step4_cohort_retention.md
│   └── step5_acquisition_analysis.md
│
└── sql/
    ├── 01_data_exploration.sql
    ├── 02_funnel_analysis.sql
    ├── 03_cohort_retention.sql
    └── 04_acquisition_customer_value.sql
```

---

## 9. SQL Files

### `01_data_exploration.sql`

Explores:

- total event volume
- observation period
- unique users
- event distribution
- funnel-related users
- acquisition source / medium
- transaction-ID quality
- purchase-revenue completeness

### `02_funnel_analysis.sql`

Builds:

- timestamp-ordered sequential funnel
- step conversion rates
- overall conversion rates
- funnel drop-off metrics
- sample-user validation

### `03_cohort_retention.sql`

Builds:

- first-visit cohorts
- weekly user activity
- cohort-relative week numbers
- weekly retained-user counts
- retention rates
- final retention matrix

### `04_acquisition_customer_value.sql`

Builds:

- cleaned acquisition-channel groups
- equal 30-day user observation windows
- 30-day purchase conversion
- valid repeat-purchase measurement
- observed revenue
- observed revenue per acquired user
- revenue missing-rate checks

---

## 10. Python Visualization

`notebook/visualization.ipynb`:

- loads exported BigQuery results
- validates expected funnel, retention, and acquisition results
- creates the four project visualizations
- preserves missing cohort observations as missing values

---

## 11. Limitations

- The dataset is a public, obfuscated GA4 sample rather than complete internal company data.
- `user_pseudo_id` is an anonymized GA4 user/device identifier and should not be interpreted as a verified individual customer.
- The funnel is user-level across the full observed period rather than session-level.
- Funnel stages are not linked to the same individual product.
- Retention is defined as any observed GA4 activity in a given week.
- Some traffic-source information is obfuscated or unavailable.
- Some purchase events contain invalid or missing transaction IDs.
- Some purchase events contain missing revenue.
- Advertising-spend data are unavailable.
- CAC and ROAS cannot be calculated.
- Observed 30-day revenue is not full customer lifetime value.
- All channel and cohort comparisons are descriptive and do not establish causality.

---

## 12. Potential Next Analyses

With richer production data, the analysis could be extended to:

- session-level funnel analysis
- funnel conversion by acquisition channel
- funnel conversion by device or product category
- cohort retention by acquisition channel
- purchaser vs non-purchaser retention
- experiment or A/B test analysis
- CAC and ROAS analysis using advertising-spend data
- longer-horizon customer value and LTV analysis