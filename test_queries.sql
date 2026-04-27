-- ============================================================================
-- TEST QUERIES: Various performance issues for analysis
-- ============================================================================

-- Query 1: MISSING INDEX - Full table scan on orders
-- Issue: No index on order_date, causing full table scan
-- Expected optimization: Add index on order_date
SELECT o.id, o.total_amount, c.first_name, c.last_name
FROM orders o
JOIN customers c ON o.customer_id = c.id
WHERE o.order_date >= '2024-01-01'
ORDER BY o.order_date DESC;

-- Query 2: INEFFICIENT JOIN ORDER - Large table first
-- Issue: Inefficient join order, should filter first
-- Expected optimization: Reorder joins, add WHERE clause optimization
SELECT p.name, p.price, c.name as category_name, SUM(oi.quantity) as total_sold
FROM products p
JOIN categories c ON p.category_id = c.id
JOIN order_items oi ON p.id = oi.product_id
JOIN orders o ON oi.order_id = o.id
WHERE o.status = 'delivered'
GROUP BY p.id, p.name, p.price, c.name
ORDER BY total_sold DESC;

-- Query 3: SUBQUERY INSTEAD OF JOIN - Inefficient subquery
-- Issue: Correlated subquery instead of JOIN
-- Expected optimization: Convert to JOIN
SELECT c.first_name, c.last_name, c.email
FROM customers c
WHERE c.id IN (
    SELECT DISTINCT o.customer_id
    FROM orders o
    WHERE o.total_amount > 100
    AND o.status = 'delivered'
);

-- Query 4: MISSING COMPOSITE INDEX - Multiple WHERE conditions
-- Issue: No composite index for common filter combination
-- Expected optimization: Add composite index on (status, order_date)
SELECT COUNT(*) as order_count, AVG(total_amount) as avg_amount
FROM orders
WHERE status IN ('delivered', 'shipped')
AND order_date >= NOW() - INTERVAL '30 days'
AND total_amount > 50;

-- Query 5: INEFFICIENT LIKE PATTERN - Leading wildcard
-- Issue: LIKE with leading wildcard prevents index usage
-- Expected optimization: Suggest full-text search or different approach
SELECT id, first_name, last_name, email
FROM customers
WHERE first_name LIKE '%john%'
OR last_name LIKE '%smith%'
OR email LIKE '%gmail%';

-- Query 6: UNNECESSARY DISTINCT - Already unique
-- Issue: DISTINCT on already unique column
-- Expected optimization: Remove unnecessary DISTINCT
SELECT DISTINCT c.id, c.email, c.first_name
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.status = 'delivered';

-- Query 7: INEFFICIENT GROUP BY - Missing index
-- Issue: GROUP BY without supporting index
-- Expected optimization: Add index on grouped columns
SELECT 
    DATE(order_date) as order_day,
    status,
    COUNT(*) as order_count,
    SUM(total_amount) as daily_revenue
FROM orders
WHERE order_date >= NOW() - INTERVAL '7 days'
GROUP BY DATE(order_date), status
ORDER BY order_day DESC, status;

-- Query 8: COMPLEX SUBQUERY - Can be optimized
-- Issue: Complex nested subquery
-- Expected optimization: Use window functions or CTEs
SELECT 
    p.name,
    p.price,
    (SELECT AVG(oi2.unit_price) 
     FROM order_items oi2 
     JOIN products p2 ON oi2.product_id = p2.id 
     WHERE p2.category_id = p.category_id) as avg_category_price
FROM products p
WHERE p.price > (
    SELECT AVG(price) * 1.2
    FROM products p3
    WHERE p3.category_id = p.category_id
);

-- Query 9: MISSING FOREIGN KEY INDEX - Slow joins
-- Issue: No index on foreign key columns
-- Expected optimization: Add indexes on foreign key columns
SELECT 
    c.name as category,
    COUNT(p.id) as product_count,
    AVG(p.price) as avg_price,
    SUM(COALESCE(oi.quantity, 0)) as total_sold
FROM categories c
LEFT JOIN products p ON c.id = p.category_id
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY c.id, c.name
ORDER BY total_sold DESC;

-- Query 10: INEFFICIENT ORDER BY - No supporting index
-- Issue: ORDER BY on non-indexed columns
-- Expected optimization: Add composite index for ORDER BY
SELECT 
    o.id,
    o.order_date,
    o.total_amount,
    c.first_name,
    c.last_name
FROM orders o
JOIN customers c ON o.customer_id = c.id
WHERE o.status IN ('delivered', 'shipped')
ORDER BY o.total_amount DESC, o.order_date DESC
LIMIT 20;

-- Query 11: FUNCTION IN WHERE CLAUSE - Prevents index usage
-- Issue: Function on column in WHERE clause
-- Expected optimization: Rewrite to avoid function on column
SELECT id, first_name, last_name, registration_date
FROM customers
WHERE EXTRACT(YEAR FROM registration_date) = 2024
AND EXTRACT(MONTH FROM registration_date) >= 6;

-- Query 12: CARTESIAN PRODUCT RISK - Missing join condition
-- Issue: Potential cartesian product
-- Expected optimization: Add proper join conditions
SELECT p.name, c.name, o.total_amount
FROM products p, categories c, orders o
WHERE p.price > 100
AND c.id = 1
AND o.status = 'delivered';

-- Query 13: INEFFICIENT UNION - Can use UNION ALL
-- Issue: UNION instead of UNION ALL when duplicates don't matter
-- Expected optimization: Use UNION ALL for better performance
SELECT 'High Value' as customer_type, first_name, last_name, email
FROM customers c
WHERE c.id IN (SELECT customer_id FROM orders WHERE total_amount > 500)
UNION
SELECT 'Frequent' as customer_type, first_name, last_name, email
FROM customers c
WHERE c.id IN (SELECT customer_id FROM orders GROUP BY customer_id HAVING COUNT(*) > 2);

-- Query 14: REDUNDANT JOINS - Same table joined multiple times
-- Issue: Unnecessary multiple joins to same table
-- Expected optimization: Consolidate joins
SELECT 
    c1.first_name,
    c1.last_name,
    o1.total_amount,
    c2.email
FROM customers c1
JOIN orders o1 ON c1.id = o1.customer_id
JOIN customers c2 ON c1.id = c2.id
WHERE o1.status = 'delivered'
AND c1.city = 'New York';

-- Query 15: INEFFICIENT LIMIT WITH OFFSET - Deep pagination
-- Issue: Large OFFSET causing performance issues
-- Expected optimization: Use cursor-based pagination
SELECT id, first_name, last_name, email, registration_date
FROM customers
WHERE status = 'active'
ORDER BY registration_date DESC
LIMIT 10 OFFSET 10000;
