-- Data-quality profiling for Sample - Superstore (SQLite)
-- Run after scripts/load_superstore.py. Checks 1-2 use Orders_raw (as published);
-- the rest use Orders (duplicates removed).

-- 1. Row counts and date range
SELECT COUNT(*) AS order_lines,
       COUNT(DISTINCT "Order ID") AS orders,
       COUNT(DISTINCT "Customer ID") AS customers,
       MIN("Order Date") AS first_order, MAX("Order Date") AS last_order,
       MAX("Ship Date") AS last_ship
FROM Orders_raw;

-- 2. Exact duplicate lines (identical on every column except Row ID)
SELECT "Order ID", "Product ID", "Order Date", Sales, Quantity,
       COUNT(*) AS copies, GROUP_CONCAT("Row ID") AS row_ids
FROM Orders_raw
GROUP BY "Order ID", "Order Date", "Ship Date", "Ship Mode", "Customer ID", "Customer Name",
         Segment, "Country/Region", City, "State/Province", "Postal Code", Region,
         "Product ID", Category, "Sub-Category", "Product Name", Sales, Quantity, Discount, Profit
HAVING COUNT(*) > 1;

-- 3. Product IDs used for more than one product name
SELECT "Product ID", COUNT(DISTINCT "Product Name") AS names,
       GROUP_CONCAT(DISTINCT "Product Name") AS product_names
FROM Orders
GROUP BY "Product ID"
HAVING COUNT(DISTINCT "Product Name") > 1;

-- 4. Product names used for more than one Product ID
SELECT "Product Name", COUNT(DISTINCT "Product ID") AS ids
FROM Orders
GROUP BY "Product Name"
HAVING COUNT(DISTINCT "Product ID") > 1;

-- 5. Orders with inconsistent order-level attributes
SELECT "Order ID",
       COUNT(DISTINCT "Customer ID") AS customers,
       COUNT(DISTINCT Region)        AS regions,
       COUNT(DISTINCT City)          AS cities,
       COUNT(DISTINCT "Ship Mode")   AS ship_modes,
       COUNT(DISTINCT "Order Date")  AS order_dates
FROM Orders
GROUP BY "Order ID"
HAVING COUNT(DISTINCT "Customer ID") > 1 OR COUNT(DISTINCT Region) > 1
    OR COUNT(DISTINCT City) > 1 OR COUNT(DISTINCT "Ship Mode") > 1
    OR COUNT(DISTINCT "Order Date") > 1;

-- 6. US postal codes that lost their leading zero (fewer than 5 digits)
SELECT COUNT(*) AS lines_with_short_us_postal_code
FROM Orders
WHERE "Country/Region" = 'United States' AND LENGTH("Postal Code") < 5;

-- 7. Customers ordering from more than one region (location belongs to the order)
SELECT COUNT(*) AS customers_in_multiple_regions
FROM (SELECT "Customer ID" FROM Orders GROUP BY "Customer ID"
      HAVING COUNT(DISTINCT Region) > 1);

-- 8. Lines shipped after the last order year (needs date table to extend into 2027)
SELECT COUNT(*) AS lines, ROUND(SUM(Sales), 2) AS sales
FROM Orders
WHERE "Ship Date" >= '2027-01-01';

-- 9. Returns: line-level join (fan-out) vs distinct returned orders
SELECT (SELECT COUNT(*) FROM Orders o JOIN Returns r ON r."Order ID" = o."Order ID") AS returned_lines,
       (SELECT COUNT(DISTINCT "Order ID") FROM Returns) AS returned_orders;
