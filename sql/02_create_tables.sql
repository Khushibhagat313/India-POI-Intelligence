-- ============================================================
-- India POI Intelligence — Step 2: Create Tables
-- ============================================================
-- Creates 3 tables: amenity, leisure, building
-- Run this AFTER 01_create_database.sql
-- ============================================================

USE poi_intelligence;

-- Table 1: AMENITY
CREATE TABLE IF NOT EXISTS amenity (
    node_id BIGINT PRIMARY KEY,
    name VARCHAR(255),
    amenity_type VARCHAR(100),
    longitude DECIMAL(10,7),
    latitude DECIMAL(10,7)
);

-- Table 2: LEISURE
CREATE TABLE IF NOT EXISTS leisure (
    node_id BIGINT PRIMARY KEY,
    name VARCHAR(255),
    leisure_type VARCHAR(100),
    longitude DECIMAL(10,7),
    latitude DECIMAL(10,7)
);

-- Table 3: BUILDING
CREATE TABLE IF NOT EXISTS building (
    node_id BIGINT PRIMARY KEY,
    name VARCHAR(255),
    building_type VARCHAR(100),
    longitude DECIMAL(10,7),
    latitude DECIMAL(10,7)
);

SHOW TABLES;
