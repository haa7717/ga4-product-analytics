# STEP 3 - Sequential Funnel Analysis

## Funnel Definition

view_item
→ add_to_cart
→ begin_checkout
→ purchase

A user is counted at a funnel stage only when the next event occurs after the preceding funnel event.

## Funnel Results

| Stage | Users | Step Conversion | Overall Conversion |
|---|---:|---:|---:|
| view_item | 61,252 | 100.00% | 100.00% |
| add_to_cart | 12,052 | 19.68% | 19.68% |
| begin_checkout | 4,909 | 40.73% | 8.01% |
| purchase | 2,833 | 57.71% | 4.63% |

## Drop-off

| Transition | Drop-off Users | Drop-off Rate |
|---|---:|---:|
| view_item → add_to_cart | 49,200 | 80.32% |
| add_to_cart → begin_checkout | 7,143 | 59.27% |
| begin_checkout → purchase | 2,076 | 42.29% |

## Key Finding

The largest observed funnel bottleneck is between view_item and add_to_cart.

Only 19.68% of users who viewed an item subsequently reached the add_to_cart stage in the sequential funnel.

## Interpretation

The result identifies the pre-cart stage as the largest observed conversion bottleneck.

However, the analysis does not establish why users failed to add an item to the cart.

Possible drivers such as product information, pricing, promotion, usability, or customer intent would require additional event data or controlled experiments.

## Potential Product Follow-up

Further analysis could segment the view-to-cart conversion rate by:

- acquisition source
- device category
- product category
- new vs returning users

Additional event instrumentation or A/B testing could then be used to investigate potential causes of the observed drop-off.

## Limitations

- The funnel is calculated at the user level across the full observed period.
- Funnel steps are not required to occur within the same session.
- Repeated events may occur for the same user.
- The analysis identifies behavioral drop-off but does not establish causal explanations.