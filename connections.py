#!/usr/bin/env python3
"""
Simple PostgreSQL Connection Demo
Opens multiple connections to a PostgreSQL database
"""

import psycopg2
import time

def open_connections(num_connections=50):
    """Open multiple PostgreSQL connections"""
    
    # Database configuration
    db_config = {
        'host': 'localhost',
        'database': 'postgres',
        'user': 'postgres',
        'password': 'Aa123456',
        'port': 5432
    }
    
    connections = []
    
    print(f"Opening {num_connections} PostgreSQL connections...")
    
    for i in range(num_connections):
        try:
            conn = psycopg2.connect(
                host=db_config['host'],
                database=db_config['database'],
                user=db_config['user'],
                password=db_config['password'],
                port=db_config['port']
            )
            connections.append(conn)
            print(f"Connection {i+1}/{num_connections} opened successfully")
            
        except Exception as e:
            print(f"Failed to open connection {i+1}: {e}")
    
    print(f"\nTotal connections opened: {len(connections)}")
    
    # Keep connections alive for a while
    print("Keeping connections alive for 30 seconds...")
    time.sleep(1000)
    
    # Close all connections
    print("Closing all connections...")
    for i, conn in enumerate(connections):
        try:
            conn.close()
            print(f"Connection {i+1} closed")
        except Exception as e:
            print(f"Error closing connection {i+1}: {e}")
    
    print("Done!")

if __name__ == "__main__":
    # Change this number to open more or fewer connections
    open_connections(100)