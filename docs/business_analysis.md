# Business analysis artefacts

All figures come from the Olist dataset analysis in this repository. Impact, effort, likelihood and priority ratings
are the author's judgement, not measured values.

## 1. KPI definitions

| KPI | Definition | Baseline |
|---|---|---|
| Late delivery rate | Late delivered orders ÷ eligible delivered orders × 100 (late = delivery date after estimated date, by calendar day) | 6.77% |
| Average delay | Average days late among late orders | 10.62 days |
| Severe late rate | Orders more than 7 days late ÷ eligible delivered orders × 100 | 2.97% |
| Average review score | Mean score by delivery status (latest review per order) | 2.27 late; 4.29 on time or early |
| Low-review rate | Reviews scoring 1 or 2 ÷ reviewed orders × 100 | 62.42% late; 9.27% on time or early |
| Seller handling time | Days from purchase to carrier pickup | 6.0 late; 3.0 on time |
| Carrier transit time | Days from carrier pickup to delivery | 27.9 late; 7.9 on time |
| Six-month repeat rate | Customers who reorder after first delivery and within six months ÷ eligible customers × 100 | 1.36% late-first; 1.84% on-time-first |
| State performance | Late orders ÷ delivered orders per state (minimum 30 orders) | Rio de Janeiro 12.11% |
| High-risk month late rate | Late rate in Nov 2017, Feb 2018 and Mar 2018 | About 15% |

## 2. Process maps

The process is inferred from order timestamps in the dataset; it is not Olist's internal process.

![As-Is](../images/process_as_is.png)

![To-Be](../images/process_to_be.png)

## 3. Root-cause summary

| Possible cause | Evidence | Strength |
|---|---|---|
| Slow carrier transit | About 87% of the extra time in late orders | Strong |
| Slow seller handling | Handling doubles for late orders (3 to 6 days) but is only about 13% of the extra time | Moderate |
| High-risk periods | Three months hold about 48% of late orders; volume alone does not explain it | Moderate, cause unknown |
| Weak routes | Rio de Janeiro transit 11.9 days vs 5.6 in São Paulo with similar seller handling | Moderate |
| Promised dates too tight | Thin gaps in Alagoas (8.7 days) and Maranhão (9.6 days) vs 11.1 in São Paulo | Weak overall, stronger in the Northeast |
| Product or seller mix, distance | Not tested | Unknown |

## 4. Recommendations

| # | Recommendation | Impact | Effort | Main limitation |
|---|---|---|---|---|
| 1 | Improve carrier performance on high-risk routes | High | High | No carrier names in the data; distance may explain part of it |
| 2 | Plan for high-risk periods | High | Medium | Causes unknown; spikes may not repeat |
| 3 | Set realistic promised dates | Medium | Medium | Longer promises can lower the late rate without faster delivery; track sales |
| 4 | Set seller handover targets | Medium | Low to Medium | Handling is only about 13% of extra time |
| 5 | Early-warning alerts and customer messages | Medium | Medium to High | A handover-only rule would catch about 22% of late orders, with about 4 in 5 flags false |

**Suggested order:** start with 4 and 3 (cheap, quick to pilot), plan 2 before the next busy period, test 5 on past orders first,
and treat 1 as the larger longer-term project.

## 5. User stories (examples)

1. As a **logistics manager**, I want a weekly report of late rate, severe late rate and transit days by state, so that I can focus
   carrier discussions on the worst routes.
   *Accepted when* every state with at least 30 orders is listed, refreshed weekly, with trends. *Data gap:* carrier name is not recorded.
2. As a **seller manager**, I want a monthly ranked list of sellers with at least 30 orders, so that I can coach those causing the most delays.
   *Accepted when* the list shows orders, late orders and late rate.
3. As a **customer service lead**, I want a flag when an order is not handed to the carrier within the handover limit, so that we can warn the customer early.
   *Accepted when* the flag is raised within a day of the limit and tested on past orders first.
4. As a **customer**, I want a realistic estimated delivery date for my area, so that I can plan around it.
   *Accepted when* the late rate per state falls below a level agreed with the business.

**Data requirements:** carrier name per order, delay reason code, clean customer ID, cost data.

## 6. Implementation plan

| Phase | Key activities | Output | Monitoring measure |
|---|---|---|---|
| 1. Baseline validation | Check current delivery records; fill gaps such as carrier names and delay reasons | Current baseline | Late rate, data completeness |
| 2. Initial pilot | Start seller handover monitoring; test realistic promised dates in selected states | Pilot results | Handover time, late rate, sales |
| 3. High-risk planning | Investigate earlier high-risk months; prepare for similar periods | Action plan | Monthly orders, late rate |
| 4. Alert testing | Test handover-based alerts on past orders | Alert assessment | Late orders caught, false alerts |
| 5. Carrier and route work | Collect carrier and route data; review long-transit routes | Improvement plan | Transit time, route late rate |
| 6. Final review | Compare results with the baseline; decide whether to expand | Review and decision | KPI and review changes |

## 7. Risk register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Outdated historical data | High | High | Refresh the analysis with current records before setting targets |
| Missing carrier information | High | High | Capture carrier names and route details |
| Inaccurate order-status updates | Medium | High | Capture events automatically where possible; check status data regularly |
| Seller resistance to handover targets | Medium | Medium | Involve sellers in the pilot; review results before wider targets |
| Too many false alerts | High | Medium | Test alerts on past orders; adjust rules before live use |
| Lower sales from longer promised dates | Medium | High | Pilot revised dates in selected states; monitor sales |
