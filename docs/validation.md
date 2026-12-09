# SQL vs Power BI validation

Every dashboard visual was rebuilt as a SQLite query ([`sql/visual-validation/`](../sql/visual-validation/))
and compared with the Power BI value. Year = 2026 unless stated; duplicates removed.

## Page 1 – Sales & Business Health
| Visual | SQL | Power BI | Match |
|---|---|---|---|
| Total Sales / Sales PY | $745,567.53 / $613,933.58 | $745.57K / $613.93K | ✅ |
| Sales YoY % / Profit Margin % / Return Rate % | 21.44% / 12.87% / 6.09% | same | ✅ |
| 3-month rolling average, Dec 2026 | $95,701.44 | $95,701.44 | ✅ |
| Regional scorecard (Sales · YoY · Margin · Return rate) | Central $147,853.60 · −0.51% · 5.12% · 3.68%<br>East $216,567.04 · 18.50% · 15.74% · 2.62%<br>South $122,905.86 · 31.30% · 7.20% · 2.20%<br>West $258,241.03 · 36.66% · 17.59% · 13.00% | same | ✅ |

## Page 2 – Profitability & Discount
| Visual | SQL | Power BI | Match |
|---|---|---|---|
| Sales by category | Technology $272,419.17 · Office Supplies $253,835.44 · Furniture $219,312.93 | same | ✅ |
| Margin by category | 18.66% · 16.44% · 1.53% | same | ✅ |
| Margin by discount band | 0%: 29.87% · 1–20%: 13.23% · 21–40%: −17.58% · >40%: −92.48% | same | ✅ |
| Loss-making sub-categories | Tables −$8,092.27 · Machines −$2,830.61 · Supplies −$944.29 · Bookcases −$658.19 | same | ✅ |
| Rank in category (dense) | Furniture: Chairs 1, Tables 2, Bookcases 3, Furnishings 4 | same | ✅ |

## Page 3 – Regions, Customers & Operations
| Visual | SQL | Power BI | Match |
|---|---|---|---|
| Return rate / Repeat customer rate / Avg days to ship | 6.09% / 70.88% / 3.94 | 6.09% / 70.88% / 3.9 | ✅ |
| Return rate by region | West 13.00% · Central 3.68% · East 2.62% · South 2.20% | same | ✅ |
| Sales on returned orders | West $52,174.37 · East $15,385.82 · South $5,890.95 · Central $2,050.92 | same | ✅ |
| Repeat customer rate by year | 2023 45.12% · 2024 54.94% · 2025 58.35% · 2026 70.88% | same | ✅ |
| Avg days to ship by mode | Same Day 0.06 · First 2.19 · Second 3.24 · Standard 5.01 | same | ✅ |

## Issues caught during validation
- **AI-generated KPI query returned a wrong repeat-customer rate (88.12% instead of 70.88%).**
  It divided by order-level rows instead of customers, and grouped by Order ID + Customer ID,
  which splits the two multi-customer orders (return rate 6.08% instead of 6.09%).
  Fixed by giving each metric its own grain; see `page3-kpi-cards.sql`.
- **DAX return rate showed 5.79% in every region.** The measure counted `DimOrder[OrderKey]`,
  which the single-direction Region filter cannot reach. Fixed by counting `FactSales[OrderKey]`.
- **Rolling average extended into Jan–Feb 2027** (date table runs to 2027). Fixed by returning
  blank when there are no sales in the period.
- **Dynamic insight text showed a meaningless YoY when no single year was selected.** Fixed with
  a `HASONEVALUE(DimDate[Year])` guard.

## Reconciliation example: order date vs ship date (2026)
Sales by Order Date $745,567.53 − shipped in 2027 $5,349.90 + ordered in 2025, shipped in 2026 $2,856.36
= Sales by Ship Date **$743,073.99**.

## Simulator and drill-through checks (Year 2026)

| Check | Expected | Result |
|---|---|---|
| Discount cap 80%, volume lost 0% (no change) | Simulated profit = Total Profit = $95,926.35 | Pass |
| Discount cap 20%, volume lost 0% | $167,872.77, margin 20.53%, +$71,946, 463 lines of 3,379 | Pass |
| Discount cap 20%, volume lost 20% | about $163,047 | Checked against SQL |
| Drill-through West, 2026 | $258.24K, 17.59%, 13.00%, 71 returned of 546 orders | Pass |
| West returned orders by state | California 52 of 344 (15.12%), Washington 11 of 96 (11.46%) | Pass |

The same figures were recomputed independently in SQL/Python from the source data.
