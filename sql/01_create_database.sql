-- ============================================================
-- India POI Intelligence — Step 1: Create Database
-- ============================================================
-- This script creates the main database for our project.
-- Run this in MySQL Workbench before creating tables.
-- ============================================================

-- Create the database (skip if it already exists)
CREATE DATABASE IF NOT EXISTS poi_intelligence;

-- Switch to the new database
USE poi_intelligence;

-- Confirm database is selected
SELECT DATABASE() AS current_database;
