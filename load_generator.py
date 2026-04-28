#!/usr/bin/env python3
"""
Database Load Generator
Runs random queries from queries.json to generate load on the database
"""

import json
import random
import time
import psycopg
import os
from typing import List, Dict
import threading
import argparse
from datetime import datetime

class DatabaseLoadGenerator:
    def __init__(self, db_config: Dict[str, str], queries_file: str = "queries.json"):
        self.db_config = db_config
        self.queries = self._load_queries(queries_file)
        self.running = False
        
    def _load_queries(self, queries_file: str) -> List[Dict]:
        """Load queries from JSON file"""
        try:
            with open(queries_file, 'r') as f:
                data = json.load(f)
                return data['queries']
        except FileNotFoundError:
            print(f"Error: {queries_file} not found")
            return []
        except json.JSONDecodeError:
            print(f"Error: Invalid JSON in {queries_file}")
            return []
    
    def _get_connection(self):
        """Create database connection"""
        try:
            # Build connection string for psycopg3
            conn_str = f"host={self.db_config['host']} port={self.db_config['port']} dbname={self.db_config['database']} user={self.db_config['user']}"
            if self.db_config['password']:
                conn_str += f" password={self.db_config['password']}"
            
            conn = psycopg.connect(conn_str, autocommit=True)
            return conn
        except psycopg.Error as e:
            print(f"Database connection error: {e}")
            return None
    
    def _execute_query(self, query_info: Dict) -> bool:
        """Execute a single query"""
        conn = self._get_connection()
        if not conn:
            return False
            
        try:
            with conn.cursor() as cursor:
                start_time = time.time()
                cursor.execute(query_info['query'])
                
                # Fetch results to complete the query execution
                try:
                    cursor.fetchall()
                except psycopg.ProgrammingError:
                    # Some queries might not return results (e.g., INSERT, UPDATE)
                    pass
                    
                execution_time = time.time() - start_time
                
                print(f"[{datetime.now().strftime('%H:%M:%S')}] "
                      f"Executed: {query_info['query_name']} "
                      f"({execution_time:.3f}s)")
            
            conn.close()
            return True
            
        except psycopg.Error as e:
            print(f"Query execution error: {e}")
            if conn:
                conn.close()
            return False
    
    def run_single_query(self):
        """Run a single random query"""
        if not self.queries:
            print("No queries loaded")
            return False
            
        query_info = random.choice(self.queries)
        return self._execute_query(query_info)
    
    def run_continuous_load(self, interval: float = 1.0, max_queries: int = None):
        """Run queries continuously with specified interval"""
        self.running = True
        query_count = 0
        
        print(f"Starting continuous load generation...")
        print(f"Interval: {interval}s, Max queries: {max_queries or 'unlimited'}")
        print("Press Ctrl+C to stop")
        
        try:
            while self.running:
                if max_queries and query_count >= max_queries:
                    break
                    
                self.run_single_query()
                query_count += 1
                
                if interval > 0:
                    time.sleep(interval)
                    
        except KeyboardInterrupt:
            print("\nStopping load generation...")
            self.running = False
        
        print(f"Executed {query_count} queries")
    
    def run_concurrent_load(self, num_threads: int = 10, duration: int = 1200):
        """Run concurrent load with multiple threads"""
        self.running = True
        threads = []
        
        print(f"Starting concurrent load with {num_threads} threads for {duration}s")
        
        def worker():
            while self.running:
                self.run_single_query()
                time.sleep(random.uniform(0.1, 2.0))  # Random interval
        
        # Start threads
        for i in range(num_threads):
            thread = threading.Thread(target=worker, name=f"LoadThread-{i+1}")
            thread.daemon = True
            thread.start()
            threads.append(thread)
            print(f"Thread {i+1} started")
        # Run for specified duration
        try:
            time.sleep(duration)
        except KeyboardInterrupt:
            print("\nStopping concurrent load...")
        
        self.running = False
        
        # Wait for threads to finish
        for thread in threads:
            thread.join(timeout=1.0)
        
        print("Concurrent load generation completed")

def main():
    parser = argparse.ArgumentParser(description='Database Load Generator')
    parser.add_argument('--host', default='localhost', help='Database host')
    parser.add_argument('--port', default='5432', help='Database port')
    parser.add_argument('--database', default='ecom_demo', help='Database name')
    parser.add_argument('--user', default='postgres', help='Database user')
    parser.add_argument('--password', default='', help='Database password')
    parser.add_argument('--mode', choices=['single', 'continuous', 'concurrent'], 
                       default='concurrent', help='Load generation mode')
    parser.add_argument('--interval', type=float, default=1.0, 
                       help='Interval between queries (seconds)')
    parser.add_argument('--max-queries', type=int, 
                       help='Maximum number of queries to run')
    parser.add_argument('--threads', type=int, default=10, 
                       help='Number of concurrent threads')
    parser.add_argument('--duration', type=int, default=60, 
                       help='Duration for concurrent mode (seconds)')
    
    args = parser.parse_args()
    
    # Database configuration
    db_config = {
        'host': args.host,
        'port': args.port,
        'database': args.database,
        'user': args.user,
        'password': args.password or os.getenv('DB_PASSWORD', '')
    }
    
    # Create load generator
    generator = DatabaseLoadGenerator(db_config)
    
    if not generator.queries:
        print("No queries loaded. Exiting.")
        return
    
    print(f"Loaded {len(generator.queries)} queries")
    
    # Run based on mode
    if args.mode == 'single':
        generator.run_single_query()
    elif args.mode == 'continuous':
        generator.run_continuous_load(args.interval, args.max_queries)
    elif args.mode == 'concurrent':
        generator.run_concurrent_load(args.threads, args.duration)

if __name__ == "__main__":
    main()