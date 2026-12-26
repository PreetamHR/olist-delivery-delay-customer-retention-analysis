# Delivery Delays, Customer Reviews and Repeat Purchases

**A business analytics case study on 96,470 delivered e-commerce orders (Olist, Brazil)**

*SQL (SQLite) · Excel · Power BI · KPI design · process mapping · recommendations*

---

## What this project asks

When an online order arrives late, what happens to the customer's review, and do they come back to buy again?
And if a business wanted to fix delivery, where should it start?

I used the public Olist e-commerce dataset (99,441 orders, 2016-2018) to answer five questions:

1. How often do orders arrive late, and by how much?
2. Do late orders get lower review scores?
3. Are customers whose first order was late less likely to order again within six months?
4. Which states, sellers and months have the biggest delivery problems, and is the delay lost with the seller or the carrier?
5. What should a business improve first, and how should it measure success?

This was done as my MBA (Business Analytics) minor project at Amity University Online, using secondary data only.

## Key findings

| Question | Result |
|---|---|
| Late rate | **6.77%** of 96,470 delivered orders arrived after the estimated date (average delay 10.62 days; 2.97% were more than 7 days late) |
| Reviews | Late orders averaged **2.27** out of 5 vs **4.29** for on-time orders; 62.42% of late-order reviews scored 1 or 2 vs 9.27% |
| Repeat buying | Only 3.00% of customers ordered twice. Six-month repeat rate: **1.36%** (late first order) vs **1.84%** (on-time first order) |
| Is that gap real? | **Not statistically significant** (z = 1.80, p = 0.071; 95% interval for the gap 0.02 to 0.93 percentage points) |
| Where the time is lost | About **87%** of the extra time in late orders is carrier transit; about 13% is seller handling |
| Problem areas | Rio de Janeiro (12.11% late rate, 22.88% of all late orders) and five Northeast states (Alagoas 21.41%, Maranhão 17.43%, Sergipe 15.22%, Piauí 13.87%, Ceará 13.76%) |
| Problem months | Nov 2017, Feb 2018 and Mar 2018 held about **48%** of late orders from 22% of orders |
| Early-warning signal | Late rate rises from 4.57% (handover within 2 days) to 21.68% (8+ days) |

**Honest reading:** late delivery is strongly linked to poor reviews. Its link to repeat buying is small and
inconclusive in this data, so the business case for fixing delivery rests mainly on customer satisfaction.
These are associations, not proof of cause.

## Dashboard (Power BI)

**1. Overview**
![Overview](images/dashboard_1_overview.png)

**2. Problem areas by state and seller**
![Problem areas](images/dashboard_2_problem_areas.png)

**3. Retention**
![Retention](images/dashboard_3_retention.png)

## Business analysis

- As-Is and To-Be delivery process maps: [`images/process_as_is.png`](images/process_as_is.png), [`images/process_to_be.png`](images/process_to_be.png)
- KPI definitions, root causes, five recommendations, user stories, implementation plan and risk register:
  [`docs/business_analysis.md`](docs/business_analysis.md)

## How it was done

1. **Data checks** - duplicates, missing and impossible dates, orders with several reviews, table links (`sql/01`).
2. **Business rules** - an order is *late* if its delivery date is after the estimated date, compared by calendar day;
   customers are identified by `customer_unique_id`; one (latest) review per order.
3. **Repeat purchasing** - a repeat counts only if the customer orders again *after* the first order was delivered and
   within six months, and only customers with at least six months of follow-up are included.
4. **Analysis in SQL** - KPIs, cohorts, state/seller/month comparisons, handling vs transit time.
5. **Statistical test in Excel** - two-proportion z-test on the repeat rates ([`excel/`](excel/two_proportion_z_test.md)).
6. **Dashboard in Power BI** - measures documented in [`powerbi/dax_measures.md`](powerbi/dax_measures.md).

## Recommendations (summary)

| # | Recommendation | Why |
|---|---|---|
| 1 | Improve carrier performance on high-risk routes | Most of the extra time is in transit |
| 2 | Plan for high-risk periods | Three months hold about half of late orders |
| 3 | Set more realistic promised dates where gaps are thin | Highest late rates in Alagoas and Maranhão |
| 4 | Set seller handover targets | Slow handover goes with higher late rates |
| 5 | Add early-warning alerts and customer messages | Handover time can flag some at-risk orders (but would miss most late orders) |

Impact and effort ratings are my own judgement; there is no cost data in the dataset.

## Repository structure

```
├── README.md
├── sql/            10 numbered SQL scripts (run in order) + README
├── powerbi/        DAX measures and dashboard description
├── excel/          z-test formulas and result
├── docs/           business analysis: KPIs, root causes, recommendations, plan, risks
├── images/         dashboard screenshots and process maps
└── data/           how to download and load the dataset (data not included)
```

## Reproduce it

1. Download the dataset from Kaggle (see [`data/README.md`](data/README.md)).
2. Load the CSV files into SQLite with DB Browser for SQLite (table names are listed there).
3. Run `sql/01` to `sql/10` in order; expected results are in comments.
4. Export the three dashboard tables as CSV and load them into Power BI; add the measures from `powerbi/dax_measures.md`.

## Limitations

- Data covers one company's orders from 2016 to 2018, so results may not match current conditions or other markets.
  Brazil is used as a case study; nothing here is claimed about the Indian market.
- Only customers who left a review are in the review analysis.
- The study shows associations, not causes. Product, price and destination may also matter.
- Repeat buyers are rare (especially in the late group), delivery month affects repeat rates, and the late-vs-on-time
  repeat result is inconclusive.
- The dataset has no carrier names, seller locations, delay reasons or cost data, so carrier-level and financial
  analysis were not possible.

## Data source and attribution

Olist, & Sionek, A. (2018). *Brazilian E-Commerce Public Dataset by Olist* [Data set]. Kaggle.
https://doi.org/10.34740/KAGGLE/DSV/195341

The dataset is not included here and keeps its own licence (described on Kaggle as CC BY-NC-SA 4.0).
The SQL scripts, documentation and screenshots in this repository are under the MIT licence (see `LICENSE`).

## About me

**Preetham H R** - MBA (Business Analytics), Amity University Online.
Interested in business analysis, data analytics and healthcare/business problem solving.

LinkedIn: (https://www.linkedin.com/in/preetham-h-r-b184862b7) · The full academic report is available on request.
