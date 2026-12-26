# SQL scripts

Run the scripts **in numeric order** in DB Browser for SQLite (Execute SQL tab) after loading the CSV files
as described in [`../data/README.md`](../data/README.md). Scripts 02, 03, 05, 06, 07, 08 and 10 create tables that
later scripts depend on, so click **Write Changes** (Ctrl+S) after each one.

| Script | What it does |
|---|---|
| 01_data_quality_checks.sql | Row counts, duplicates, missing and impossible dates, review problems, table links |
| 02_eligible_orders.sql | Clean table of 96,470 delivered orders, late flag, late rate and average delay |
| 03_reviews_latest.sql | One (latest) review per order |
| 04_reviews_vs_delivery.sql | Review scores for late vs on-time orders, by delay band and by state |
| 05_customer_orders_repeat_rate.sql | Order sequence per customer, overall repeat rate, same-day second orders |
| 06_first_order_cohort_kpi5.sql | Six-month repeat rate by first-order delivery group, and a season check |
| 07_order_value_and_revenue.sql | Order value, value exposed to late delivery, follow-up revenue |
| 08_problem_areas.sql | Late rate by state, seller and month |
| 09_root_cause_handling_vs_transit.sql | Seller handling time vs carrier transit time, promised vs actual days |
| 10_dashboard_tables_and_handover_check.sql | Tables for Power BI and the handover-time early-warning check |

Expected results are written next to the queries as comments so you can check your own run.
