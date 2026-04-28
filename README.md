# trunkload - PostgreSQL Performance Analysis Demo (E-commerce Demo Database)

This demo provides a comprehensive test environment for analyzing PostgreSQL query performance with realistic data at scale. It creates a complete e-commerce database schema with 1 million records per table and includes various queries that demonstrate common performance issues.

## Overview

The demo consists of three main components:
- **Schema Setup**: Creates tables with proper relationships and indexes
- **Data Generation**: Populates tables with 1M realistic records each
- **Performance Testing**: Provides 15 test queries with various optimization opportunities

## Quick Start

### Prerequisites
- PostgreSQL server running and accessible
- `psql` command-line tool installed
- Sufficient disk space (approximately 2-3 GB for the full dataset)

### Setup Instructions

1. **Connect to PostgreSQL**
   ```bash
   psql -h localhost -U your_username -d your_database
   ```

2. **Create the Schema**
   ```bash
   psql -h localhost -U your_username -d your_database -f test/test_schema.sql
   ```

3. **Load Sample Data** (This will take several minutes)
   ```bash
   psql -h localhost -U your_username -d your_database -f test/data.sql
   ```

4. **Run Performance Tests**
   ```bash
   psql -h localhost -U your_username -d your_database -f test/test_queries.sql
   ```

5. **Test connections**
```bash
uv run ./connections.py 
```

## Database Schema

The demo creates a realistic e-commerce database with the following tables:

### Tables Structure
- **categories** (1M records) - Product categories
- **products** (1M records) - Product catalog with category relationships
- **customers** (1M records) - Customer information with various statuses
- **orders** (1M records) - Order history with multiple statuses
- **order_items** (1M records) - Individual items within orders

### Key Features
- Proper foreign key relationships
- Realistic data distribution
- Multiple indexes for common query patterns
- Custom enum types for status fields
- Automatic timestamp updates via triggers

## Test Queries

The `test_queries.sql` file contains 15 different queries that demonstrate common performance issues:

1. **Missing Index** - Full table scan on date columns
2. **Inefficient Join Order** - Large table joins without proper filtering
3. **Subquery vs JOIN** - Correlated subqueries that should be JOINs
4. **Missing Composite Index** - Multiple WHERE conditions without supporting indexes
5. **Inefficient LIKE Patterns** - Leading wildcards preventing index usage
6. **Unnecessary DISTINCT** - DISTINCT on already unique columns
7. **Inefficient GROUP BY** - Grouping without supporting indexes
8. **Complex Subqueries** - Nested queries that can be optimized
9. **Missing FK Indexes** - Foreign key columns without indexes
10. **Inefficient ORDER BY** - Sorting without supporting indexes
11. **Functions in WHERE** - Column functions preventing index usage
12. **Cartesian Products** - Missing join conditions
13. **Inefficient UNION** - UNION instead of UNION ALL
14. **Redundant Joins** - Multiple joins to the same table
15. **Deep Pagination** - Large OFFSET causing performance issues

## Performance Analysis

Each query in the test suite is designed to highlight specific optimization opportunities:

### Common Issues Demonstrated
- Missing or inefficient indexes
- Poor join strategies
- Suboptimal query structure
- Unnecessary operations
- Pagination problems

### Expected Optimizations
- Index recommendations
- Query rewriting suggestions
- Join order improvements
- Alternative approaches for complex operations

## Data Characteristics

The generated data includes:
- **Realistic Names**: Common first/last names and email domains
- **Geographic Distribution**: US cities, states, and ZIP codes
- **Temporal Patterns**: Orders and registrations spread over realistic timeframes
- **Status Distribution**: Realistic distribution of order and customer statuses
- **Price Ranges**: Varied product pricing from $1 to $1000
- **Inventory Levels**: Stock quantities from 0 to 1000

## Usage Tips

### Performance Monitoring
```sql
-- Enable query timing
\timing on

-- Show query execution plans
EXPLAIN ANALYZE your_query_here;

-- Monitor active queries
SELECT * FROM pg_stat_activity WHERE state = 'active';
```

### Index Analysis
```sql
-- Check index usage
SELECT schemaname, tablename, indexname, idx_scan, idx_tup_read, idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;

-- Find unused indexes
SELECT schemaname, tablename, indexname, idx_scan
FROM pg_stat_user_indexes
WHERE idx_scan = 0;
```

### Table Statistics
```sql
-- Update table statistics
ANALYZE;

-- Check table sizes
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

## Cleanup

To remove all demo data and tables:
```sql
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TYPE IF EXISTS customer_status;
DROP TYPE IF EXISTS order_status;
DROP FUNCTION IF EXISTS update_updated_at_column();
```

## Notes

- Data generation may take 10-15 minutes depending on your system
- The full dataset requires approximately 2-3 GB of disk space
- Some queries are intentionally inefficient for demonstration purposes
- Always run `ANALYZE` after loading data to update query planner statistics