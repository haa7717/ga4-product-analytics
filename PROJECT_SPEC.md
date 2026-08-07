# Product Analytics with GA4 BigQuery

## Objective

This project analyzes public GA4 e-commerce event data using BigQuery SQL to identify user conversion bottlenecks, measure cohort retention, and compare customer behavior across acquisition sources.

## Dataset

Google Merchandise Store GA4 BigQuery public sample dataset.

Dataset:
bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*

Period:
2020-11-01 to 2021-01-31

The dataset contains obfuscated GA4 event-level data and should not be interpreted as the complete internal dataset of Google Merchandise Store.

## Business Questions

### Q1. Funnel Analysis
Where do users drop off in the purchase funnel?

Funnel:
view_item
→ add_to_cart
→ begin_checkout
→ purchase

### Q2. Cohort Retention
How does user retention differ across first-observed user cohorts?

Users will be grouped by the week in which they are first observed in the dataset.

### Q3. Acquisition Performance
How does purchase behavior differ across acquisition sources?

Metrics:
- Users
- Purchasers
- Purchase conversion rate
- Purchase count
- Revenue per user

### Q4. Repeat Purchase and Customer Value
Which user groups show stronger repeat-purchase behavior and customer value?

Metrics:
- Repeat purchase rate
- Purchase frequency
- Observed-period revenue per user

## Core Metrics

- Funnel conversion rate
- Step-to-step conversion rate
- Weekly cohort retention
- Purchase conversion rate
- Repeat purchase rate
- Revenue per user

## Tools

- Google BigQuery
- SQL
- Python
- pandas
- matplotlib

## Limitations

The dataset covers only three months.

Therefore, this project does not claim to estimate full customer lifetime value.

Revenue-per-user metrics should be interpreted only within the observed data period.

The dataset is obfuscated and may contain NULL, placeholder, or internally inconsistent values.

## Final Deliverables

- SQL queries
- Python visualizations
- GitHub README
- 1–2 page analytics summary