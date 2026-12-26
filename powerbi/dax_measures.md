# Power BI measures and columns

The dashboard reads three CSV files exported from SQLite: `dashboard_orders`, `first_order_cohort` and `seller_summary`
(see `sql/10_dashboard_tables_and_handover_check.sql`).

## Measures in `dashboard_orders`

```DAX
Delivered Orders = COUNTROWS(dashboard_orders)

Late Orders = SUM(dashboard_orders[is_late])

Late Rate = DIVIDE([Late Orders], [Delivered Orders])

Avg Delay Days = CALCULATE(AVERAGE(dashboard_orders[days_diff]), dashboard_orders[is_late] = 1)

Avg Review Score = AVERAGE(dashboard_orders[review_score])

Low Review Rate =
DIVIDE(
    CALCULATE(COUNTROWS(dashboard_orders),
              dashboard_orders[review_score] >= 1,
              dashboard_orders[review_score] <= 2),
    COUNT(dashboard_orders[review_score])
)

Severe Late Rate = DIVIDE(SUM(dashboard_orders[severe_late]), [Delivered Orders])

Share of All Late = DIVIDE([Late Orders], CALCULATE([Late Orders], ALL(dashboard_orders)))

Avg Days To Carrier = AVERAGE(dashboard_orders[days_to_carrier])

Avg Days In Transit = AVERAGE(dashboard_orders[days_in_transit])
```

## Calculated columns in `dashboard_orders`

```DAX
Delay Band =
SWITCH(TRUE(),
  dashboard_orders[days_diff] <= 0, "0 On time or early",
  dashboard_orders[days_diff] <= 3, "1 Late 1-3 days",
  dashboard_orders[days_diff] <= 7, "2 Late 4-7 days",
  dashboard_orders[days_diff] <= 14, "3 Late 8-14 days",
  "4 Late 15+ days")

Order Month = DATE(YEAR(dashboard_orders[purchase_date]), MONTH(dashboard_orders[purchase_date]), 1)
```

## `first_order_cohort`

```DAX
First Order Group = IF(first_order_cohort[is_late] = 1, "Late first order", "On-time or early first order")

Cohort Customers = COUNTROWS(first_order_cohort)

Returned Customers = SUM(first_order_cohort[repeat_6m])

Repeat Rate 6M = DIVIDE([Returned Customers], [Cohort Customers])
```

## `seller_summary`

```DAX
Seller Short = LEFT(seller_summary[seller_id], 6)

Seller Late Rate = DIVIDE(SUM(seller_summary[late_orders]), SUM(seller_summary[orders]))
```

The seller table uses a filter of `orders >= 30` and a Top 15 filter on `late_orders`.

## Dashboard pages

1. **Overview** - six KPI cards, average review score by delay band, orders and late rate by month, state slicer.
2. **Problem areas** - state table, seller handling vs carrier transit by state, top 15 sellers.
3. **Retention** - six-month repeat rate by first-order group, group sizes, test result.
