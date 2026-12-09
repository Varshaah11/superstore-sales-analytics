# Data-quality log

All checks are reproducible with [`sql/profiling/data_quality_checks.sql`](../sql/profiling/data_quality_checks.sql).

| # | Issue found | Scale | Treatment | Impact on reported numbers |
|---|---|---|---|---|
| 1 | Exact duplicate order lines (Row ID 392 = 391, 1700 = 1699) | 2 lines, both in 2023 | Removed in Power Query and SQL (keep lowest Row ID) | All-years sales $2,326,534.35 → **$2,326,153.86**; 2025–2026 unaffected |
| 2 | Product IDs used for two different product names | 32 IDs, 343 lines, ~$97.9K sales | DimProduct grain = Product ID + Product Name, with a surrogate key (1,894 rows) | None at category/sub-category level (each pair stays in the same sub-category); product-level views show Product ID next to the name |
| 3 | Product names used under more than one Product ID | 17 names | Documented; Product ID shown in product tables | Product-level only |
| 4 | Orders carrying 4 different Customer IDs | 2 orders (CA-2025-121465, CA-2026-130494) | Order-level metrics are grouped by Order ID only | Grouping by Order + Customer would change 2026 return rate from 6.09% to 6.08% |
| 5 | Order ID shipping to two cities | CA-2023-131807, CA-2026-131807 (Calgary/Edmonton) | Location kept at order-line grain | Negligible |
| 6 | US postal codes missing leading zero | 438 lines | Stored as text and left-padded to 5 digits in Power Query | Map accuracy only |
| 7 | Customers ordering from several regions | 766 of 804 customers | Location modelled on the order (DimLocation), not on the customer | Prevents wrong regional attribution |
| 8 | Ship dates in January 2027 | 46 lines, $5,349.90 | Date table extended to 2027-12-31 | Needed for Sales by Ship Date |
| 9 | Returns is at order grain, Orders at line grain | 800 returned lines vs 296 returned orders | All return metrics count distinct orders | Avoids a 2.7× overstated return count |

Not found: NULL values in any column.

**Open item for the data owner:** confirm the canonical name for each of the 32 shared Product IDs, and whether the ID is still being reused for new products.
