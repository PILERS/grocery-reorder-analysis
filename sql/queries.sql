-- Tables: weekly  (product_category, week, units, sales)
--         vendors (product_category, manufacturer_id, brand, units, sales)

-- name: forecasts
-- Two simple guesses for each week, using only the weeks before it
SELECT product_category,
       week,
       units,
       LAG(units, 1) OVER w AS last_week,
       AVG(units) OVER (PARTITION BY product_category ORDER BY week
                        ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING) AS avg_4_weeks,
       AVG(units) OVER (PARTITION BY product_category ORDER BY week
                        ROWS BETWEEN 8 PRECEDING AND 1 PRECEDING) AS avg_8_weeks
FROM weekly
WINDOW w AS (PARTITION BY product_category ORDER BY week)
ORDER BY product_category, week;

-- name: unit_price
-- Average price per unit, used to turn units into dollars
SELECT product_category, SUM(sales) / SUM(units) AS price
FROM weekly
GROUP BY product_category;

-- name: vendor_targets
-- Outside vendors we buy a lot from, in categories where other vendors compete.
-- Store-brand products are left out because the retailer already controls them.
WITH shares AS (
    SELECT product_category,
           manufacturer_id,
           brand,
           sales,
           SUM(sales) OVER (PARTITION BY product_category) AS category_sales,
           RANK() OVER (PARTITION BY product_category ORDER BY sales DESC) AS place
    FROM vendors
)
SELECT manufacturer_id AS vendor,
       product_category,
       ROUND(sales) AS sales,
       ROUND(100.0 * sales / category_sales, 1) AS share_pct,
       place AS rank_in_category
FROM shares
WHERE brand = 'National'
  AND 1.0 * sales / category_sales BETWEEN 0.15 AND 0.40
ORDER BY sales DESC
LIMIT 10;

-- name: locked_in
-- Categories where one outside vendor has more than half of sales
WITH shares AS (
    SELECT product_category, manufacturer_id, brand, sales,
           SUM(sales) OVER (PARTITION BY product_category) AS category_sales
    FROM vendors
)
SELECT product_category, manufacturer_id AS vendor,
       ROUND(sales) AS sales,
       ROUND(100.0 * sales / category_sales, 1) AS share_pct
FROM shares
WHERE brand = 'National' AND sales > 0.5 * category_sales
ORDER BY share_pct DESC;
