# Two-proportion z-test (Excel)

Question: is the six-month repeat rate of customers with a late first order different from customers with an
on-time or early first order?

| | A | B | C | D |
|---|---|---|---|---|
| 1 | Group | Customers | Returned | Rate |
| 2 | On-time first order | 49587 | 911 | `=C2/B2` |
| 3 | Late first order | 2652 | 36 | `=C3/B3` |

| Cell | Label | Formula |
|---|---|---|
| B5 | Pooled rate | `=(C2+C3)/(B2+B3)` |
| B6 | Standard error | `=SQRT(B5*(1-B5)*(1/B2+1/B3))` |
| B7 | Difference | `=D2-D3` |
| B8 | z | `=B7/B6` |
| B9 | p-value | `=2*(1-NORM.S.DIST(ABS(B8),TRUE))` |
| B11 | Standard error (separate) | `=SQRT(D2*(1-D2)/B2+D3*(1-D3)/B3)` |
| B12 | 95% interval, lower | `=B7-1.96*B11` |
| B13 | 95% interval, upper | `=B7+1.96*B11` |

**Result:** 1.84% vs 1.36%, difference 0.48 percentage points, z = 1.80, p = 0.071,
95% interval 0.02 to 0.93 percentage points. The difference is not statistically significant at the 5% level.
