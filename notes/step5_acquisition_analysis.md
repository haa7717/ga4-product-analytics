# STEP 5 - Acquisition Channel and 30-Day Customer Behavior

## Analysis Objective

This analysis compares customer behavior across acquisition channels using a consistent 30-day observation window after each user's first_visit event.

## Observation Window

Only users with first_visit_date on or before 2021-01-01 are included.

This ensures that every included user can be observed for a complete 30-day period before the dataset ends on 2021-01-31.

A total of 170,413 eligible acquired users are included in the analysis.

## Acquisition Channel Definition

Acquisition channels are derived from the GA4 first-user traffic source and medium.

Channels are grouped into:

- Google Organic
- Direct
- Google CPC
- Referral
- Obfuscated / Other

Obfuscated values such as <Other> and (data deleted) are grouped separately and should not be interpreted as identifiable marketing channels.

## 30-Day Channel Performance

| Channel | Acquired Users | Purchasers | Purchase Conversion | Valid Purchasers | Repeat Purchasers | Repeat Purchase Rate | Observed Revenue / Acquired User | Revenue Missing |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Google Organic | 59,875 | 955 | 1.59% | 863 | 88 | 10.20% | 1.38 | 3.16% |
| Obfuscated / Other | 52,118 | 798 | 1.53% | 700 | 84 | 12.00% | 1.26 | 2.86% |
| Direct | 40,532 | 609 | 1.50% | 539 | 62 | 11.50% | 1.22 | 5.34% |
| Google CPC | 9,403 | 156 | 1.66% | 134 | 14 | 10.45% | 1.64 | 3.06% |
| Referral | 8,485 | 116 | 1.37% | 103 | 10 | 9.71% | 1.37 | 2.76% |

## Key Findings

Among identifiable acquisition channels, Google CPC records the highest observed 30-day purchase conversion rate at 1.66%.

Google CPC also records the highest observed 30-day revenue per acquired user at 1.64.

Google Organic has the largest identifiable acquisition volume, with 59,875 eligible acquired users, while maintaining a 1.59% purchase conversion rate.

Repeat-purchase rates among identifiable channels are relatively close, ranging from 9.71% for Referral to 11.50% for Direct.

Obfuscated / Other records a 12.00% repeat-purchase rate but cannot be interpreted as a specific acquisition channel because its source information is intentionally unavailable or obfuscated.

## Interpretation

The results suggest that acquisition volume alone does not fully describe downstream customer behavior.

Google CPC has lower acquisition volume than Google Organic and Direct but shows the highest observed purchase conversion and revenue per acquired user in the sample.

However, the differences are descriptive and should not be interpreted as evidence that Google CPC is the most efficient marketing channel.

Advertising spend is unavailable, so CAC, ROAS, and incremental channel efficiency cannot be evaluated.

## Data Quality

Revenue is available for most observed purchase events.

Revenue missing rates range from 2.76% to 5.34% across the reported channels.

Direct has the highest revenue missing rate at 5.34%, so revenue comparisons involving Direct should be interpreted with slightly greater caution.

Repeat-purchase calculations use only distinct valid transaction IDs.

NULL and "(not set)" transaction IDs are excluded.

## Potential Business Follow-up

Further analysis could investigate:

- funnel conversion by acquisition channel
- cohort retention by acquisition channel
- product-category mix by acquisition channel
- purchase frequency among acquired users
- customer value after incorporating acquisition cost

With advertising-spend data, CAC and ROAS could be added to evaluate actual channel efficiency.

## Limitations

- The public GA4 dataset is obfuscated.
- Some acquisition information is unavailable or replaced with placeholders.
- Some purchase events have missing revenue values.
- Some purchase events have invalid or missing transaction IDs.
- Advertising spend is unavailable.
- CAC and ROAS cannot be calculated.
- Observed 30-day revenue is not full customer lifetime value.
- Channel differences are descriptive and do not establish causality.