# ============================================================
# India POI Intelligence — Step 3: Load Data into MySQL
# ============================================================
# This script reads the 3 cleaned CSV files and loads them
# into the MySQL database 'poi_intelligence'.
#
# Prerequisites:
#   1. Run 01_create_database.sql and 02_create_tables.sql first
#   2. Install mysql-connector-python:
#      pip install mysql-connector-python
#
# Usage:
#   python load_data.py
# ============================================================

import pandas as pd
import mysql.connector
from mysql.connector import Error


# ============================================================
# MySQL Connection Settings
# ============================================================
# IMPORTANT: Replace 'your_password' with your actual MySQL
# root password before running this script.
# ============================================================

DB_CONFIG = {
    'host': 'localhost',
    'port': 3306,
    'user': 'root',
    'password': '@Mysql2026',  
    'database': 'poi_intelligence'
}


def connect_to_mysql():
    """
    Establishes a connection to the MySQL database.
    Returns the connection object if successful, None otherwise.
    """
    try:
        connection = mysql.connector.connect(**DB_CONFIG)
        if connection.is_connected():
            print(f"Connected to MySQL Server (version {connection.get_server_info()})")
            print(f"Database: {DB_CONFIG['database']}")
            return connection
    except Error as e:
        print(f"Error connecting to MySQL: {e}")
        return None


def load_csv_to_table(connection, csv_path, table_name, type_column):
    """
    Loads a cleaned CSV file into a MySQL table.
    
    Parameters:
        connection : MySQL connection object
        csv_path   : path to the cleaned CSV file
        table_name : name of the target MySQL table
        type_column: name of the type column (e.g., 'amenity_type')
    
    Uses INSERT IGNORE to skip rows with duplicate node_id values.
    Data is inserted in batches of 1000 for better performance.
    """
    # Read the cleaned CSV
    df = pd.read_csv(csv_path)
    print(f"\nLoading {table_name}: {len(df):,} rows from {csv_path}")

    # Replace NaN with None (MySQL NULL)
    df = df.where(pd.notnull(df), None)

    # Prepare the INSERT IGNORE query
    # INSERT IGNORE skips rows that would cause a duplicate key error
    query = f"""
        INSERT IGNORE INTO {table_name} 
        (node_id, name, {type_column}, longitude, latitude)
        VALUES (%s, %s, %s, %s, %s)
    """

    cursor = connection.cursor()
    batch_size = 1000
    inserted = 0

    # Insert data in batches for better performance
    for i in range(0, len(df), batch_size):
        batch = df.iloc[i:i + batch_size]

        # Convert each row to a tuple
        values = [
            (
                int(row['node_id']),
                str(row['name']) if row['name'] is not None else None,
                str(row[type_column]) if row[type_column] is not None else None,
                float(row['longitude']) if row['longitude'] is not None else None,
                float(row['latitude']) if row['latitude'] is not None else None
            )
            for _, row in batch.iterrows()
        ]

        cursor.executemany(query, values)
        connection.commit()
        inserted += len(values)

        # Print progress every 10,000 rows
        if inserted % 10000 == 0 or inserted == len(df):
            print(f"  {table_name}: {inserted:,} / {len(df):,} rows loaded")

    cursor.close()
    print(f"  {table_name}: Done! Total rows loaded = {inserted:,}")


def main():
    """
    Main function — connects to MySQL and loads all 3 datasets.
    """
    # Step 1: Connect to MySQL
    connection = connect_to_mysql()
    if connection is None:
        print("Failed to connect. Check your credentials in DB_CONFIG.")
        return

    try:
        # Step 2: Load each cleaned CSV into its table
        load_csv_to_table(
            connection,
            csv_path='../Dataset/amenity_clean.csv',
            table_name='amenity',
            type_column='amenity_type'
        )

        load_csv_to_table(
            connection,
            csv_path='../Dataset/leisure_clean.csv',
            table_name='leisure',
            type_column='leisure_type'
        )

        load_csv_to_table(
            connection,
            csv_path='../Dataset/building_clean.csv',
            table_name='building',
            type_column='building_type'
        )

        # Step 3: Verify row counts
        cursor = connection.cursor()
        print("\n" + "=" * 50)
        print("VERIFICATION — Row counts in MySQL")
        print("=" * 50)

        for table in ['amenity', 'leisure', 'building']:
            cursor.execute(f"SELECT COUNT(*) FROM {table}")
            count = cursor.fetchone()[0]
            print(f"  {table}: {count:,} rows")

        cursor.close()

    except Error as e:
        print(f"Error during data loading: {e}")

    finally:
        # Always close the connection
        if connection.is_connected():
            connection.close()
            print("\nMySQL connection closed.")


if __name__ == '__main__':
    main()
