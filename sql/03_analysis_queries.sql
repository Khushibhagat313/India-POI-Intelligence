-- ============================================================
-- India POI Intelligence — Step 4: Analysis Queries
-- ============================================================
-- 10 SQL queries analyzing 400,000+ POIs across India
-- Concepts: GROUP BY, JOINs, CASE WHEN, Window Functions,
--           Subqueries, UNION ALL
-- Run this AFTER loading data into MySQL
-- ============================================================

USE poi_intelligence;


-- ============================================================
-- Q1: What are the top 10 most common amenity types across India?
-- ============================================================
-- WHY: Understanding which amenities are most common helps us
-- see what infrastructure India prioritises — places of worship,
-- fuel stations, schools, hospitals, etc.
--
-- CONCEPTS: GROUP BY, COUNT(), ORDER BY DESC, LIMIT
-- ============================================================

SELECT 
    amenity_type,
    COUNT(*) AS total_count
FROM amenity
GROUP BY amenity_type
ORDER BY total_count DESC
LIMIT 10;


-- ============================================================
-- Q2: What percentage of total POIs does each amenity category
--     represent?
-- ============================================================
-- WHY: Raw counts don't tell the full story. Percentages help
-- us understand the relative distribution — e.g., do fuel
-- stations make up 5% or 25% of all amenities?
--
-- CONCEPTS: GROUP BY, COUNT(), derived column with subquery
-- ============================================================

SELECT 
    amenity_type,
    COUNT(*) AS total_count,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM amenity), 
        2
    ) AS percentage
FROM amenity
GROUP BY amenity_type
ORDER BY total_count DESC;


-- ============================================================
-- Q3: How does healthcare infrastructure compare to food
--     infrastructure?
-- ============================================================
-- WHY: This is a real-world policy question — does India have
-- more hospitals and clinics, or more restaurants and cafes?
-- The answer reveals infrastructure priorities.
--
-- CONCEPTS: CASE WHEN, conditional aggregation, GROUP BY
-- ============================================================

SELECT 
    CASE 
        WHEN amenity_type IN ('hospital', 'clinic', 'doctors') 
            THEN 'Healthcare'
        WHEN amenity_type IN ('restaurant', 'cafe', 'fast_food') 
            THEN 'Food'
    END AS sector,
    COUNT(*) AS total_pois
FROM amenity
WHERE amenity_type IN (
    'hospital', 'clinic', 'doctors',
    'restaurant', 'cafe', 'fast_food'
)
GROUP BY sector
ORDER BY total_pois DESC;


-- ============================================================
-- Q4: What are the top 5 leisure categories across India?
-- ============================================================
-- WHY: Leisure spots like parks and playgrounds indicate
-- quality of life infrastructure. This shows what types of
-- recreational spaces are most available.
--
-- CONCEPTS: GROUP BY, COUNT(), ORDER BY DESC, LIMIT
-- ============================================================

SELECT 
    leisure_type,
    COUNT(*) AS total_count
FROM leisure
GROUP BY leisure_type
ORDER BY total_count DESC
LIMIT 5;


-- ============================================================
-- Q5: Which POI types appear in both amenity and leisure tables?
-- ============================================================
-- WHY: Some places might be tagged as both an amenity and a
-- leisure spot (e.g., swimming_pool, playground). Finding
-- overlaps helps understand data quality and tagging patterns.
--
-- CONCEPTS: INNER JOIN on matching type names
-- ============================================================

SELECT DISTINCT
    a.amenity_type AS common_type
FROM amenity a
INNER JOIN leisure l 
    ON a.amenity_type = l.leisure_type;


-- ============================================================
-- Q6: Rank all amenity types by count using window functions
-- ============================================================
-- WHY: Unlike LIMIT which cuts off results, RANK() assigns a
-- position to every amenity type, letting us see the full
-- ranking in one view.
--
-- CONCEPTS: RANK(), OVER(), ORDER BY inside window function
-- ============================================================

SELECT 
    amenity_type,
    COUNT(*) AS total_count,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS rank_position
FROM amenity
GROUP BY amenity_type
ORDER BY rank_position;


-- ============================================================
-- Q7: What is the running total of POIs ordered by category
--     frequency?
-- ============================================================
-- WHY: A cumulative/running total shows how quickly we reach
-- the bulk of POIs. If the top 5 categories cover 80% of all
-- POIs, that's a useful insight (Pareto principle).
--
-- CONCEPTS: SUM() OVER(), cumulative window function
-- ============================================================

SELECT 
    amenity_type,
    COUNT(*) AS category_count,
    SUM(COUNT(*)) OVER (ORDER BY COUNT(*) DESC) AS running_total
FROM amenity
GROUP BY amenity_type
ORDER BY category_count DESC;


-- ============================================================
-- Q8: Find amenity types that have above-average POI count
-- ============================================================
-- WHY: This filters out rare/niche amenity types and shows
-- only the categories that appear more frequently than average.
-- Useful for identifying dominant infrastructure types.
--
-- CONCEPTS: Subquery, AVG(), HAVING
-- ============================================================

SELECT 
    amenity_type,
    COUNT(*) AS total_count
FROM amenity
GROUP BY amenity_type
HAVING total_count > (
    SELECT AVG(type_count)
    FROM (
        SELECT COUNT(*) AS type_count
        FROM amenity
        GROUP BY amenity_type
    ) AS avg_table
)
ORDER BY total_count DESC;


-- ============================================================
-- Q9: Categorize all amenities into broader groups using CASE
-- ============================================================
-- WHY: With 100+ amenity types, it's hard to see the big
-- picture. Grouping into sectors like Healthcare, Education,
-- Food, Transport, and Finance gives a strategic view.
--
-- CONCEPTS: CASE WHEN (multi-condition), GROUP BY, ORDER BY
-- ============================================================

SELECT 
    CASE 
        WHEN amenity_type IN ('hospital', 'clinic', 'doctors', 
                              'pharmacy', 'dentist', 'blood_bank') 
            THEN 'Healthcare'
        WHEN amenity_type IN ('school', 'college', 'university', 
                              'library') 
            THEN 'Education'
        WHEN amenity_type IN ('restaurant', 'cafe', 'fast_food', 
                              'bar') 
            THEN 'Food'
        WHEN amenity_type IN ('bus_station', 'fuel', 'parking', 
                              'taxi') 
            THEN 'Transport'
        WHEN amenity_type IN ('bank', 'atm', 'post_office') 
            THEN 'Finance'
        ELSE 'Other'
    END AS sector,
    COUNT(*) AS total_pois
FROM amenity
GROUP BY sector
ORDER BY total_pois DESC;


-- ============================================================
-- Q10: Combined total POI count across all 3 tables by type
-- ============================================================
-- WHY: This gives us a unified view of ALL points of interest
-- regardless of which table they came from — the complete
-- picture of India's POI landscape.
--
-- CONCEPTS: UNION ALL, GROUP BY, ORDER BY
-- ============================================================

SELECT 
    poi_type,
    COUNT(*) AS total_count
FROM (
    SELECT amenity_type AS poi_type FROM amenity
    UNION ALL
    SELECT leisure_type AS poi_type FROM leisure
    UNION ALL
    SELECT building_type AS poi_type FROM building
) AS all_pois
GROUP BY poi_type
ORDER BY total_count DESC
LIMIT 20;
