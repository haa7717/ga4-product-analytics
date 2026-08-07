# STEP 4 - Cohort Retention Analysis

## Cohort Definition

Users are assigned to acquisition cohorts based on the week of their first_visit event.

Cohort weeks begin on Monday.

The partial cohort beginning 2020-10-26 is excluded from the final cohort comparison because the dataset begins on Sunday, 2020-11-01.

## Retention Definition

A user is considered retained in a given week if the same user_pseudo_id generates at least one GA4 event during that week.

Week 0 represents the user's first-visit week.

## Observation Window

2020-11-01 to 2021-01-31

Retention is evaluated from Week 0 through Week 8 where the observation window allows.

Future weeks that are not observable are kept as NULL and are not interpreted as zero retention.

## Initial Results

Week 0 retention is 100% across all observed cohorts, which is consistent with the cohort definition.

After excluding the partial first cohort, Week 1 retention generally ranges from approximately 2% to 6%.

Retention decreases substantially after Week 1 across the observed cohorts.

Several November cohorts show higher Week 1 retention than the December cohorts in the sample.

## Key Finding

The largest retention decline occurs immediately after the acquisition week.

The observed data suggest that only a relatively small share of newly acquired users return in the following week.

This identifies early post-acquisition engagement as an important area for further investigation.

## Interpretation

The cohort analysis identifies differences in observed user-return behavior but does not establish the cause of those differences.

Potential explanations could include acquisition mix, promotional activity, seasonality, product experience, or differences in user intent.

Additional segmentation or experimental data would be required before attributing retention changes to a specific product or marketing action.

## Potential Follow-up Analysis

Retention could be segmented by:

- acquisition source / medium
- new-user acquisition channel
- purchaser vs non-purchaser
- device category
- product interaction behavior

## Limitations

- The dataset covers approximately three months.
- Later cohorts have shorter observable retention windows.
- Unobserved future weeks are represented as NULL, not 0%.
- user_pseudo_id is an anonymized GA4 user/device identifier.
- Retention is defined as any observed GA4 activity during the week.
- The public sample dataset is obfuscated.
- The analysis does not establish causal explanations for differences in retention.