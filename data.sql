-- Data Generation Script for Test Schema
-- Creates 1M records per table with proper foreign key relationships

-- CATEGORIES: 1M records
INSERT INTO categories (name, description, created_at)
SELECT 
    'Category ' || generate_series,
    'Description for category ' || generate_series || '. This category contains various products related to ' || 
    CASE (generate_series % 10)
        WHEN 0 THEN 'electronics and gadgets'
        WHEN 1 THEN 'home and garden items'
        WHEN 2 THEN 'clothing and accessories'
        WHEN 3 THEN 'books and media'
        WHEN 4 THEN 'sports and outdoors'
        WHEN 5 THEN 'health and beauty'
        WHEN 6 THEN 'automotive parts'
        WHEN 7 THEN 'toys and games'
        WHEN 8 THEN 'food and beverages'
        ELSE 'office supplies'
    END,
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 365)::int
FROM generate_series(1, 1000000);

-- PRODUCTS: 1M records (referencing categories)
INSERT INTO products (name, category_id, price, stock_quantity, description, created_at, updated_at)
SELECT 
    'Product ' || generate_series || ' - ' || 
    CASE (generate_series % 15)
        WHEN 0 THEN 'Premium Edition'
        WHEN 1 THEN 'Standard Model'
        WHEN 2 THEN 'Deluxe Version'
        WHEN 3 THEN 'Professional Grade'
        WHEN 4 THEN 'Economy Choice'
        WHEN 5 THEN 'Limited Edition'
        WHEN 6 THEN 'Advanced Series'
        WHEN 7 THEN 'Basic Model'
        WHEN 8 THEN 'Pro Version'
        WHEN 9 THEN 'Elite Edition'
        WHEN 10 THEN 'Compact Size'
        WHEN 11 THEN 'Heavy Duty'
        WHEN 12 THEN 'Lightweight'
        WHEN 13 THEN 'Ultra Modern'
        ELSE 'Classic Style'
    END,
    ((generate_series - 1) % 1000000) + 1, -- category_id (1-1000000)
    (random() * 999 + 1)::decimal(10,2), -- price between $1-$1000
    (random() * 1000)::int, -- stock_quantity 0-1000
    'High-quality product with excellent features. Product ID: ' || generate_series || 
    '. Manufactured with premium materials and designed for durability.',
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 300)::int,
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 30)::int
FROM generate_series(1, 1000000);

-- CUSTOMERS: 1M records
INSERT INTO customers (email, first_name, last_name, phone, address, city, state, zip_code, country, registration_date, last_login, status)
SELECT 
    'user' || generate_series || '@' || 
    CASE (generate_series % 10)
        WHEN 0 THEN 'gmail.com'
        WHEN 1 THEN 'yahoo.com'
        WHEN 2 THEN 'hotmail.com'
        WHEN 3 THEN 'outlook.com'
        WHEN 4 THEN 'company.com'
        WHEN 5 THEN 'business.org'
        WHEN 6 THEN 'email.net'
        WHEN 7 THEN 'mail.com'
        WHEN 8 THEN 'test.edu'
        ELSE 'example.com'
    END,
    CASE (generate_series % 20)
        WHEN 0 THEN 'John' WHEN 1 THEN 'Jane' WHEN 2 THEN 'Michael' WHEN 3 THEN 'Sarah'
        WHEN 4 THEN 'David' WHEN 5 THEN 'Lisa' WHEN 6 THEN 'Robert' WHEN 7 THEN 'Emily'
        WHEN 8 THEN 'James' WHEN 9 THEN 'Jessica' WHEN 10 THEN 'William' WHEN 11 THEN 'Ashley'
        WHEN 12 THEN 'Christopher' WHEN 13 THEN 'Amanda' WHEN 14 THEN 'Daniel' WHEN 15 THEN 'Stephanie'
        WHEN 16 THEN 'Matthew' WHEN 17 THEN 'Jennifer' WHEN 18 THEN 'Anthony' ELSE 'Michelle'
    END,
    CASE (generate_series % 20)
        WHEN 0 THEN 'Smith' WHEN 1 THEN 'Johnson' WHEN 2 THEN 'Williams' WHEN 3 THEN 'Brown'
        WHEN 4 THEN 'Jones' WHEN 5 THEN 'Garcia' WHEN 6 THEN 'Miller' WHEN 7 THEN 'Davis'
        WHEN 8 THEN 'Rodriguez' WHEN 9 THEN 'Martinez' WHEN 10 THEN 'Hernandez' WHEN 11 THEN 'Lopez'
        WHEN 12 THEN 'Gonzalez' WHEN 13 THEN 'Wilson' WHEN 14 THEN 'Anderson' WHEN 15 THEN 'Thomas'
        WHEN 16 THEN 'Taylor' WHEN 17 THEN 'Moore' WHEN 18 THEN 'Jackson' ELSE 'Martin'
    END,
    '+1-' || (200 + (generate_series % 800))::text || '-' || 
    (100 + (generate_series % 900))::text || '-' || 
    (1000 + (generate_series % 9000))::text,
    (100 + (generate_series % 9900))::text || ' ' ||
    CASE (generate_series % 15)
        WHEN 0 THEN 'Main St' WHEN 1 THEN 'Oak Ave' WHEN 2 THEN 'Pine Rd'
        WHEN 3 THEN 'Elm Dr' WHEN 4 THEN 'Maple Ln' WHEN 5 THEN 'Cedar Blvd'
        WHEN 6 THEN 'Birch Way' WHEN 7 THEN 'Willow Ct' WHEN 8 THEN 'Cherry St'
        WHEN 9 THEN 'Spruce Ave' WHEN 10 THEN 'Ash Rd' WHEN 11 THEN 'Poplar Dr'
        WHEN 12 THEN 'Hickory Ln' WHEN 13 THEN 'Walnut Blvd' ELSE 'Chestnut Way'
    END,
    CASE (generate_series % 20)
        WHEN 0 THEN 'New York' WHEN 1 THEN 'Los Angeles' WHEN 2 THEN 'Chicago'
        WHEN 3 THEN 'Houston' WHEN 4 THEN 'Phoenix' WHEN 5 THEN 'Philadelphia'
        WHEN 6 THEN 'San Antonio' WHEN 7 THEN 'San Diego' WHEN 8 THEN 'Dallas'
        WHEN 9 THEN 'San Jose' WHEN 10 THEN 'Austin' WHEN 11 THEN 'Jacksonville'
        WHEN 12 THEN 'Fort Worth' WHEN 13 THEN 'Columbus' WHEN 14 THEN 'Charlotte'
        WHEN 15 THEN 'San Francisco' WHEN 16 THEN 'Indianapolis' WHEN 17 THEN 'Seattle'
        WHEN 18 THEN 'Denver' ELSE 'Boston'
    END,
    CASE (generate_series % 20)
        WHEN 0 THEN 'NY' WHEN 1 THEN 'CA' WHEN 2 THEN 'IL' WHEN 3 THEN 'TX'
        WHEN 4 THEN 'AZ' WHEN 5 THEN 'PA' WHEN 6 THEN 'TX' WHEN 7 THEN 'CA'
        WHEN 8 THEN 'TX' WHEN 9 THEN 'CA' WHEN 10 THEN 'TX' WHEN 11 THEN 'FL'
        WHEN 12 THEN 'TX' WHEN 13 THEN 'OH' WHEN 14 THEN 'NC' WHEN 15 THEN 'CA'
        WHEN 16 THEN 'IN' WHEN 17 THEN 'WA' WHEN 18 THEN 'CO' ELSE 'MA'
    END,
    (10000 + (generate_series % 90000))::text,
    'USA',
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 1095)::int, -- registered within last 3 years
    CASE WHEN random() > 0.3 THEN 
        CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 30)::int 
    ELSE NULL END, -- 30% never logged in
    CASE 
        WHEN random() < 0.85 THEN 'active'::customer_status
        WHEN random() < 0.95 THEN 'inactive'::customer_status
        ELSE 'suspended'::customer_status
    END
FROM generate_series(1, 1000000);

-- ORDERS: 1M records (referencing customers)
INSERT INTO orders (customer_id, order_date, status, total_amount, shipping_address, billing_address, payment_method, notes, created_at, updated_at)
SELECT 
    ((generate_series - 1) % 1000000) + 1, -- customer_id (1-1000000) - ensures valid FK
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 365)::int, -- order within last year
    CASE 
        WHEN random() < 0.15 THEN 'pending'::order_status
        WHEN random() < 0.25 THEN 'processing'::order_status
        WHEN random() < 0.35 THEN 'shipped'::order_status
        WHEN random() < 0.80 THEN 'delivered'::order_status
        ELSE 'cancelled'::order_status
    END,
    (random() * 2000 + 10)::decimal(12,2), -- total_amount $10-$2010
    (100 + (generate_series % 9900))::text || ' ' ||
    CASE (generate_series % 12)
        WHEN 0 THEN 'Shipping St' WHEN 1 THEN 'Delivery Ave' WHEN 2 THEN 'Package Rd'
        WHEN 3 THEN 'Express Dr' WHEN 4 THEN 'Quick Ln' WHEN 5 THEN 'Fast Blvd'
        WHEN 6 THEN 'Rush Way' WHEN 7 THEN 'Speed Ct' WHEN 8 THEN 'Swift St'
        WHEN 9 THEN 'Rapid Ave' WHEN 10 THEN 'Urgent Rd' ELSE 'Priority Dr'
    END || ', ' ||
    CASE (generate_series % 15)
        WHEN 0 THEN 'Miami, FL' WHEN 1 THEN 'Atlanta, GA' WHEN 2 THEN 'Portland, OR'
        WHEN 3 THEN 'Nashville, TN' WHEN 4 THEN 'Kansas City, MO' WHEN 5 THEN 'Tampa, FL'
        WHEN 6 THEN 'Orlando, FL' WHEN 7 THEN 'Cincinnati, OH' WHEN 8 THEN 'Pittsburgh, PA'
        WHEN 9 THEN 'St. Louis, MO' WHEN 10 THEN 'Buffalo, NY' WHEN 11 THEN 'Newark, NJ'
        WHEN 12 THEN 'Plano, TX' WHEN 13 THEN 'Henderson, NV' ELSE 'Lincoln, NE'
    END || ' ' || (20000 + (generate_series % 80000))::text,
    (200 + (generate_series % 9800))::text || ' ' ||
    CASE (generate_series % 10)
        WHEN 0 THEN 'Billing St' WHEN 1 THEN 'Invoice Ave' WHEN 2 THEN 'Payment Rd'
        WHEN 3 THEN 'Account Dr' WHEN 4 THEN 'Finance Ln' WHEN 5 THEN 'Credit Blvd'
        WHEN 6 THEN 'Charge Way' WHEN 7 THEN 'Bill Ct' WHEN 8 THEN 'Receipt St'
        ELSE 'Statement Ave'
    END || ', ' ||
    CASE (generate_series % 12)
        WHEN 0 THEN 'Richmond, VA' WHEN 1 THEN 'Birmingham, AL' WHEN 2 THEN 'Rochester, NY'
        WHEN 3 THEN 'Spokane, WA' WHEN 4 THEN 'Des Moines, IA' WHEN 5 THEN 'Modesto, CA'
        WHEN 6 THEN 'Fayetteville, NC' WHEN 7 THEN 'Tacoma, WA' WHEN 8 THEN 'Oxnard, CA'
        WHEN 9 THEN 'Fontana, CA' WHEN 10 THEN 'Columbus, GA' ELSE 'Montgomery, AL'
    END || ' ' || (30000 + (generate_series % 70000))::text,
    CASE (generate_series % 8)
        WHEN 0 THEN 'Credit Card - Visa'
        WHEN 1 THEN 'Credit Card - Mastercard'
        WHEN 2 THEN 'Credit Card - American Express'
        WHEN 3 THEN 'PayPal'
        WHEN 4 THEN 'Debit Card'
        WHEN 5 THEN 'Bank Transfer'
        WHEN 6 THEN 'Apple Pay'
        ELSE 'Google Pay'
    END,
    CASE WHEN random() > 0.7 THEN 
        CASE (generate_series % 8)
            WHEN 0 THEN 'Please handle with care - fragile items'
            WHEN 1 THEN 'Leave at front door if no answer'
            WHEN 2 THEN 'Call before delivery'
            WHEN 3 THEN 'Gift wrapping requested'
            WHEN 4 THEN 'Express delivery needed'
            WHEN 5 THEN 'Signature required'
            WHEN 6 THEN 'Business address - deliver during office hours'
            ELSE 'Special handling instructions included'
        END
    ELSE NULL END,
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 365)::int,
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 30)::int
FROM generate_series(1, 1000000);

-- ORDER_ITEMS: 1M records (referencing orders and products)
INSERT INTO order_items (order_id, product_id, quantity, unit_price, total_price, created_at)
SELECT 
    o.id, -- order_id from actual orders table
    p.id, -- product_id from actual products table
    (random() * 5 + 1)::int, -- quantity 1-6
    (random() * 500 + 5)::decimal(10,2), -- unit_price $5-$505
    ((random() * 5 + 1)::int * (random() * 500 + 5))::decimal(12,2), -- total_price = quantity * unit_price (approximated)
    CURRENT_TIMESTAMP - INTERVAL '1 day' * (random() * 365)::int
FROM (
    SELECT id, ROW_NUMBER() OVER (ORDER BY id) as rn 
    FROM orders 
    LIMIT 1000000
) o
CROSS JOIN (
    SELECT id, ROW_NUMBER() OVER (ORDER BY id) as rn 
    FROM products 
    LIMIT 1000000
) p
WHERE o.rn = p.rn;

-- CREATE INDEXES FOR BETTER PERFORMANCE
-- Indexes for foreign keys
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- Indexes for common query patterns
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_status ON customers(status);
CREATE INDEX idx_customers_registration_date ON customers(registration_date);
CREATE INDEX idx_customers_last_login ON customers(last_login);

CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_total_amount ON orders(total_amount);

CREATE INDEX idx_products_price ON products(price);
CREATE INDEX idx_products_stock_quantity ON products(stock_quantity);
CREATE INDEX idx_products_created_at ON products(created_at);

-- Composite indexes for common joins
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_order_items_order_product ON order_items(order_id, product_id);

-- ANALYZE TABLES FOR QUERY PLANNER
ANALYZE categories;
ANALYZE products;
ANALYZE customers;
ANALYZE orders;
ANALYZE order_items;

-- SUMMARY STATISTICS
SELECT 'Data Generation Complete!' as status;

SELECT 
    'categories' as table_name, 
    COUNT(*) as record_count 
FROM categories
UNION ALL
SELECT 
    'products' as table_name, 
    COUNT(*) as record_count 
FROM products
UNION ALL
SELECT 
    'customers' as table_name, 
    COUNT(*) as record_count 
FROM customers
UNION ALL
SELECT 
    'orders' as table_name, 
    COUNT(*) as record_count 
FROM orders
UNION ALL
SELECT 
    'order_items' as table_name, 
    COUNT(*) as record_count 
FROM order_items
ORDER BY table_name;