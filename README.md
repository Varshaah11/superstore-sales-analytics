# Superstore Sales Analytics: SQL, Power BI & DAX

End-to-end analytics project on the public Tableau *Sample – Superstore* dataset: profile and
clean the data in SQL, model it as a Power BI star schema, define KPIs in DAX, build a
four-page dashboard with a drill-through page and a what-if discount simulator, and
**validate every visual against an independent SQL query**.

![Sales & Business Health](Snapshots/image-5.png)

## Business problem
A retail Head of Sales needs one trusted view of how the business is doing across the US and
Canada: is revenue growing, is that growth profitable, where are returns a problem, are
customers coming back, and how fast do we ship? The answers have to be consistent across
pages, filterable by year and region, and provably correct.

## Dataset
| | |
|---|---|
| Source | Tableau Public – Sample Superstore (`sample_-_superstore.xls`), [public.tableau.com/app/sample-data](https://public.tableau.com/app/sample-data/sample_-_superstore.xls) |
| Tables | Orders (10,194 lines, 21 columns) · Returns (296 orders) · People (4 regional managers) |
| Period | January 2023 – December 2026 (ship dates run to January 2027) |
| Grain | One row per order line; 5,111 orders, 804 customers |
| After cleaning | 10,192 fact rows (2 exact duplicates removed) |

The source workbook is not stored in this repository; download it from the link above.

## Key findings (2026)
- **Sales grew 21.4%** to $745.6K (from $613.9K in 2025), driven by order volume: orders rose
  29% (1,340 → 1,723) while average order value fell from $458 to $433. Growth was strong in
  Q1, Q3 and Q4; Q2 was flat (−1.3%).
- **Profit margin is 12.9%, but Furniture earns only 1.5%.** Tables (−$8.1K), Machines (−$2.8K),
  Supplies (−$0.9K) and Bookcases (−$0.7K) lost money.
- **High discounts are associated with losses.** Lines discounted above 20% made $108K of sales
  and −$47.8K of profit (margin −17.6% at 21–40% and −92.5% above 40%). Central has the highest
  average discount (24%) and the lowest growth (−0.5%). These are associations to investigate,
  not proof of cause.
- **West has a returns problem.** 71 of 546 West orders (13.0%) had a return, versus 2–4% in the
  other regions; West accounts for 71 of all 105 returned orders. The rate has risen every
  year since 2023 (9.4%) and is highest in California (15%). Returned orders come from 68
  different customers, so it is not one account.
- **Customers are coming back more often.** The share of customers with 2+ orders in the year rose
  from 45.1% (2023) to 70.9% (2026).
- **Shipping** averages 3.9 days per order: Same Day 0.1, First Class 2.2, Second Class 3.2,
  Standard Class 5.0.

## Dashboard
| Page | Answers | Highlights |
|---|---|---|
| 01 Sales & Business Health | How are sales, profit and returns trending? | KPI cards, monthly current vs prior year, 3-month rolling average, regional scorecard with red/amber/green |
| 02 Profitability & Discount | Which categories and discount levels make or lose money? | Margin by category and discount band, category › sub-category matrix with rank, sub-category detail |
| 03 Regions, Customers & Operations | Where are returns high, are customers coming back, how fast do we ship? | Return rate by region, sales on returned orders, repeat-customer trend, days to ship by mode |
| 04 Discount Simulator | What happens to profit if we cap discounts? | What-if sliders (maximum discount, volume lost on repriced lines); simulated vs current profit, margin and lines repriced by category and region |
| Regional Detail (hidden, drill-through) | Why is this region's return rate what it is? | Right-click a region on Page 1 or 3: KPIs vs prior year, returns by state, returned sales by sub-category, returned orders by month, top customers |

Every page has five synced slicers (Year, Region, Segment, Category, Ship Mode), a Reset filters
button, a page navigator and a **dynamic insight sentence** (DAX text measure) that updates
with the selection. Thresholds: margin red < 0%, amber 0–10%; return rate amber > 6%, red > 8%;
Sales YoY red < 0%, amber 0–5%.

## Data model
Star schema, all relationships one-to-many and single direction:

```
               DimDate (2023-01-01 … 2027-12-31)
       OrderDateKey (active) │  ShipDateKey (inactive, USERELATIONSHIP)
DimCustomer ──┐              │              ┌── DimProduct (surrogate key on Product ID + Name)
DimShipMode ──┼──────── FactSales ──────────┼── DimLocation (+ Regional Manager from People)
              │   one row per order line    └── DimOrder (Is Returned flag)
```

Design decisions: location sits on the order, not the customer (766 of 804 customers ordered
in more than one region); Returns is folded into DimOrder as a flag to avoid line-level
fan-out; the date table extends into 2027 because 46 lines ship in January 2027.

## Skills demonstrated
- **SQL (SQLite):** profiling, CTEs, window functions (`DENSE_RANK`, `LAG`, rolling `SUM OVER`),
  recursive calendars, YoY and rolling averages, fan-out-safe return analysis
- **Power Query:** file-path parameter, staging queries, de-duplication, key-assignment function
- **Data modelling:** grain decisions, surrogate keys, role-playing dates, filter propagation
- **DAX:** time intelligence, `USERELATIONSHIP`, `RANKX` + `ISINSCOPE`, distinct-order ratios,what-if parameters and simulation measures (`SUMX` over order lines)
  repeat-customer logic, dynamic narrative text
- **Reporting:** KPI definitions, layout grid, custom theme, conditional formatting, drill-through page, synced slicers, reset button and navigation
- **Validation:** SQL ↔ Power BI reconciliation of every visual ([docs/validation.md](docs/validation.md))

The what-if simulator and the Regional Detail drill-through were also checked against SQL:
with no cap the simulator equals real 2026 profit ($95,926.35), and a 20% cap gives $167,872.77.

## Validation
All 14 dashboard visuals were reproduced in SQL and matched to Power BI. The process caught
four real defects: an AI-generated SQL query that reported a 88% repeat-customer rate instead
of 70.9%, a DAX filter-propagation bug (same return rate in every region), a rolling average
leaking into empty future months, and a misleading YoY in the dynamic text. Details in
[docs/validation.md](docs/validation.md); data issues in [docs/data-quality.md](docs/data-quality.md).

## Repository structure
```
├── README.md
├── scripts/load_superstore.py          # loads the .xls into SQLite and removes duplicates
├── sql/
│   ├── profiling/data_quality_checks.sql
│   ├── analysis/                       # 5 analysis problems (window functions, CTEs)
│   └── visual-validation/              # one query per dashboard visual
├── power-bi/
│   ├── Superstore-Analytics.pbix       # add after scrubbing (see below)
│   ├── dax/measures.dax
│   └── theme/superstore-sales-theme.json
└── docs/
    ├── data-quality.md
    ├── validation.md
    └── screenshots/
```

## How to run
**SQL**
```bash
pip install pandas xlrd
python scripts/load_superstore.py sample_-_superstore.xls superstore.db
# then run any .sql file in DB Browser for SQLite, DBeaver or the sqlite3 CLI
```

**Power BI**
1. Download the source workbook (link above).
2. Open `power-bi/Superstore-Analytics.pbix` in Power BI Desktop.
3. Home → Transform data → Edit parameters → set `pFilePath` to the full path of the `.xls`.
4. Refresh. Expected check: Year = 2026 shows Total Sales $745.57K and Return Rate 6.09%.

## Screenshots
| | |
|---|---|
| ![Page 1](Snapshots/image.png) | ![Page 2](Snapshots/image-1.png) |
| ![Page 3](Snapshots/image-2.png) | ![Page 4](Snapshots/image-3.png) |
| ![Regional Detail](Snapshots/image-4.png)|
## Notes
- Built with Power BI Desktop (2026) and SQLite 3.
- The data is a public sample; figures describe the sample, not a real company.
