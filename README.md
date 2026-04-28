# trunkload - PostgreSQL Performance Analysis Demo (E-commerce Demo Database)

This is a demo e-commerce database containing approximately 1 million transactions, designed for testing and development purposes.

## Database Contents

The database includes:
- Customer data
- Product catalog
- Order transactions
- Payment records
- Inventory tracking

## Loading into PostgreSQL

To load this database into PostgreSQL using `psql`, follow these steps:

1. **Create a new database** (optional):
   ```bash
   createdb ecom_demo
   ```

2. **Load the schema**:
   ```bash
   psql -d ecom_demo -f sql/ecom_schema.sql
   ```

3. **Load the data**:
   ```bash
   psql -d ecom_demo -f sql/ecom_data.sql
   ```

## Alternative: Load everything at once

You can also load schema and data in a single command:
```bash
psql -d ecom_demo -f sql/ecom_schema.sql -f sql/ecom_data.sql
```

## Database Load Generator

The `load_generator.py` script generates database load by running random queries from the `queries.json` file. This is useful for performance testing and monitoring.

### Running with uv

The load generator is designed to be run with `uv` for easy dependency management:

```bash
# Run continuous load (default mode)
uv run load_generator.py --host localhost --database ecom_demo --user postgres

# Run with custom settings
uv run load_generator.py --mode continuous --interval 0.5 --max-queries 100

# Run concurrent load with multiple threads
uv run load_generator.py --mode concurrent --threads 8 --duration 120

# Run a single random query
uv run load_generator.py --mode single
```

### Load Generator Modes

- **Single**: Execute one random query and exit
- **Continuous**: Run queries at regular intervals (default: 1 second)
- **Concurrent**: Run multiple threads simultaneously for stress testing

### Command Line Options

- `--host`: Database host (default: localhost)
- `--port`: Database port (default: 5432)
- `--database`: Database name (default: ecom_demo)
- `--user`: Database user (default: postgres)
- `--password`: Database password (or set DB_PASSWORD env var)
- `--mode`: Load generation mode (single/continuous/concurrent)
- `--interval`: Seconds between queries in continuous mode
- `--max-queries`: Maximum number of queries to run
- `--threads`: Number of concurrent threads
- `--duration`: Duration for concurrent mode (seconds)

### Example Usage

```bash
# Generate light load for 5 minutes
uv run load_generator.py --mode continuous --interval 2.0 --duration 300

# Stress test with 10 concurrent threads
uv run load_generator.py --mode concurrent --threads 10 --duration 60

# Run exactly 50 queries with 0.5s intervals
uv run load_generator.py --mode continuous --interval 0.5 --max-queries 50
```

## Requirements

- PostgreSQL 12 or higher
- Python 3.13+ with uv package manager
- Sufficient disk space (approximately 500MB for the full dataset)
- Memory: At least 2GB RAM recommended for optimal performance

The project uses `psycopg` (version 3) for modern PostgreSQL connectivity and is managed with `uv` and `pyproject.toml`.

## Usage Notes

- The dataset contains realistic but synthetic data
- Perfect for testing queries, performance optimization, and application development
- All sensitive data has been anonymized
- The load generator uses queries with known performance issues for realistic testing scenarios