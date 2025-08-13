select * from claims_data;
select * from food_listings_data;
select * from providers_ready;
select * from receivers_data;

DESC claims_data;
DESC providers_ready;
DESC receivers_data;


-- Food Providers & Receivers

-- 1. How many food providers and receivers are there in each city?
--------------------------------------------------------------
SELECT City,
       SUM(Provider_Count) AS Provider_Count,
       SUM(Receiver_Count) AS Receiver_Count
FROM (
    SELECT City, COUNT(*) AS Provider_Count, 0 AS Receiver_Count
    FROM providers_read
    GROUP BY City
    UNION ALL
    SELECT City, 0 AS Provider_Count, COUNT(*) AS Receiver_Count
    FROM receivers_data
    GROUP BY City
) AS combined
GROUP BY City;

-- 2. Which type of food provider contributes the most food (by total quantity)?
----------------------------------------------------------------------------
SELECT Provider_Type, SUM(f.Quantity) AS Total_Quantity
FROM food_listings_data f
GROUP BY Provider_Type
ORDER BY Total_Quantity DESC
LIMIT 1;

-- 3. What is the contact information of food providers in a specific city (e.g., 'New Jessica')?
---------------------------------------------------------------------------------------------
SELECT Name, Contact
FROM providers_data
WHERE City = 'New Jessica';

-- 4. Which receivers have claimed the most food?
----------------------------------------------
SELECT r.Name, SUM(f.Quantity) AS Total_Quantity_Claimed
FROM receivers_data r
JOIN claims_data c ON r.Receiver_ID = c.Receiver_ID
JOIN food_listings_data f ON c.Food_ID = f.Food_ID
WHERE c.Status = 'Completed'
GROUP BY r.Name
ORDER BY Total_Quantity_Claimed DESC
LIMIT 1;


-- Food Listings & Availability
-- 5. What is the total quantity of food available from all providers?
-------------------------------------------------------------------
SELECT SUM(Quantity) AS Total_Quantity_Available
FROM food_listings_data;

-- 6. Which city has the highest number of food listings?
------------------------------------------------------
SELECT p.City, COUNT(f.Food_ID) AS Food_Listings
FROM food_listings_data f
JOIN providers_data p ON f.Provider_ID = p.Provider_ID
GROUP BY p.City
ORDER BY Food_Listings DESC
LIMIT 1;

-- 7. What are the most commonly available food types?
----------------------------------------------------
SELECT Food_Type, COUNT(*) AS Type_Count
FROM food_listings_data
GROUP BY Food_Type
ORDER BY Type_Count DESC
LIMIT 1;



-- Claims & Distribution
-- 8. How many food claims have been made for each food item?
----------------------------------------------------------
SELECT f.Food_Name, COUNT(c.Claim_ID) AS Claim_Count
FROM claims_data c
JOIN food_listings_data f ON c.Food_ID = f.Food_ID
GROUP BY f.Food_Name
ORDER BY Claim_Count DESC;

-- 9. Which provider has had the highest number of successful food claims?
------------------------------------------------------------------------
SELECT p.Name, COUNT(c.Claim_ID) AS Successful_Claims
FROM claims_data c
JOIN food_listings_data f ON c.Food_ID = f.Food_ID
JOIN providers_data p ON f.Provider_ID = p.Provider_ID
WHERE c.Status = 'Completed'
GROUP BY p.Name
ORDER BY Successful_Claims DESC
LIMIT 1;

-- 10. What percentage of food claims are completed vs. pending vs. canceled?
--------------------------------------------------------------------------
SELECT Status,
       COUNT(*) AS Claim_Count,
       ROUND((COUNT(*) / (SELECT COUNT(*) FROM claims_data)) * 100, 2) AS Percentage
FROM claims_data
GROUP BY Status;


-- Analysis & Insights
-- 11. What is the average quantity of food claimed per receiver?
--------------------------------------------------------------
SELECT r.Name,
       ROUND(AVG(f.Quantity), 2) AS Avg_Quantity_Claimed
FROM receivers_data r
JOIN claims_data c ON r.Receiver_ID = c.Receiver_ID
JOIN food_listings_data f ON c.Food_ID = f.Food_ID
WHERE c.Status = 'Completed'
GROUP BY r.Name
ORDER BY Avg_Quantity_Claimed DESC;

-- 12. Which meal type (breakfast, lunch, dinner, snacks) is claimed the most?
---------------------------------------------------------------------------
SELECT f.Meal_Type, SUM(f.Quantity) AS Total_Quantity_Claimed
FROM claims_data c
JOIN food_listings_data f ON c.Food_ID = f.Food_ID
WHERE c.Status = 'Completed'
GROUP BY f.Meal_Type
ORDER BY Total_Quantity_Claimed DESC;

-- 13. What is the total quantity of food donated by each provider?
-----------------------------------------------------------------
SELECT p.Name, SUM(f.Quantity) AS Total_Donated
FROM providers_data p
JOIN food_listings_data f ON p.Provider_ID = f.Provider_ID
GROUP BY p.Name
ORDER BY Total_Donated DESC;





