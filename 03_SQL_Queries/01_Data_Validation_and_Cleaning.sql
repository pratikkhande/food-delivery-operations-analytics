CREATE DATABASE IF NOT EXISTS food_delivery_analysis;

USE food_delivery_analysis;

-- First run: pause here. Use MySQL Workbench's Table Data Import Wizard
-- to import Food_Delivery_Time_Prediction.csv as food_delivery_raw.
-- Use the CSV headers, preserve IDs and ISO dates as text, and check
-- numeric types. Verify 50,000 rows before continuing.
-- Run the cleaned-table creation only once in a fresh project schema.

SELECT
	COUNT(*) AS total_records
FROM food_delivery_raw;

SELECT
	*
FROM food_delivery_raw
LIMIT 10;

SELECT
	Order_ID,
    COUNT(*) AS duplicate_ID
FROM food_delivery_raw
GROUP BY Order_ID
HAVING COUNT(*) > 1;

DESCRIBE food_delivery_raw;

## Check Null values

SELECT
    COUNT(*) - COUNT(Order_ID) AS null_order_id,
    COUNT(*) - COUNT(Order_Date) AS null_order_date,
    COUNT(*) - COUNT(Order_Hour) AS null_order_hour,
    COUNT(*) - COUNT(Day_of_Week) AS null_day,
    COUNT(*) - COUNT(Is_Weekend) AS null_weekend,
    COUNT(*) - COUNT(Is_Festival) AS null_festival,
    COUNT(*) - COUNT(Weather) AS null_weather,
    COUNT(*) - COUNT(Pickup_Zone) AS null_pickup,
    COUNT(*) - COUNT(Dropoff_Zone) AS null_dropoff,
    COUNT(*) - COUNT(Vehicle_Type) AS null_vehicle,
    COUNT(*) - COUNT(Rider_Experience_Years) AS null_experience,
    COUNT(*) - COUNT(Rider_Rating) AS null_rider_rating,
    COUNT(*) - COUNT(Restaurant_Rating) AS null_restaurant_rating,
    COUNT(*) - COUNT(Cuisine_Type) AS null_cuisine,
    COUNT(*) - COUNT(Order_Items) AS null_items,
    COUNT(*) - COUNT(Restaurant_Load) AS null_load,
    COUNT(*) - COUNT(Preparation_Time_Min) AS null_prep_time,
    COUNT(*) - COUNT(Road_Distance_km) AS null_distance,
    COUNT(*) - COUNT(Delivery_Distance_Category) AS null_category,
    COUNT(*) - COUNT(Traffic_Level) AS null_traffic,
    COUNT(*) - COUNT(Number_of_Signals) AS null_signals,
    COUNT(*) - COUNT(Average_Speed_kmph) AS null_speed,
    COUNT(*) - COUNT(Delivery_Priority) AS null_priority,
    COUNT(*) - COUNT(Time_taken_min) AS null_delivery_time
FROM food_delivery_raw;

SELECT
	COUNT(*) AS null_count
FROM food_delivery_raw
WHERE Order_ID IS NULL;

## Check Empty_String

SELECT
    SUM(TRIM(Order_ID) = '') AS empty_order_id,
    SUM(TRIM(Order_Date) = '') AS empty_date,
    SUM(TRIM(Day_of_Week) = '') AS empty_day,
    SUM(TRIM(Weather) = '') AS empty_weather,
    SUM(TRIM(Pickup_Zone) = '') AS empty_pickup,
    SUM(TRIM(Dropoff_Zone) = '') AS empty_dropoff,
    SUM(TRIM(Vehicle_Type) = '') AS empty_vehicle,
    SUM(TRIM(Cuisine_Type) = '') AS empty_cuisine,
    SUM(TRIM(Restaurant_Load) = '') AS empty_load,
    SUM(TRIM(Delivery_Distance_Category) = '') AS empty_category,
    SUM(TRIM(Traffic_Level) = '') AS empty_traffic,
    SUM(TRIM(Delivery_Priority) = '') AS empty_priority
FROM food_delivery_raw;

## Check Invalid Numerical Values

SELECT
	SUM(Order_Hour NOT BETWEEN 0 AND 23) AS Invalid_hour,
    SUM(Is_Weekend NOT IN (0,1)) AS Invalid_weekend,
    SUM(Is_Festival NOT IN (0,1)) AS Invalid_festival,
    SUM(Rider_Experience_Years < 0) AS invalid_exp,
    SUM(Rider_Rating NOT BETWEEN 1 AND 5) AS invalid_rider_rating,
    SUM(Restaurant_Rating NOT BETWEEN 1 AND 5) AS invalid_restaurant_rating,
    SUM(Order_Items <= 0) AS invalid_orders,
    SUM(Preparation_Time_Min <= 0) AS invalid_prep_time,
     SUM(Road_Distance_km <= 0) AS invalid_distance,
    SUM(Number_of_Signals < 0) AS invalid_signals,
    SUM(Average_Speed_kmph <= 0) AS invalid_speed,
    SUM(Time_taken_min <= 0) AS invalid_delivery_time
FROM food_delivery_raw;

## Check Inconsistent Categorical Values

SELECT DISTINCT Day_of_Week
FROM food_delivery_raw;

SELECT DISTINCT Pickup_Zone
FROM food_delivery_raw;

SELECT DISTINCT Dropoff_Zone
FROM food_delivery_raw;

SELECT DISTINCT Vehicle_Type
FROM food_delivery_raw;

SELECT DISTINCT Cuisine_Type
FROM food_delivery_raw;

SELECT DISTINCT Restaurant_Load
FROM food_delivery_raw;

SELECT DISTINCT Delivery_Distance_Category
FROM food_delivery_raw;

SELECT DISTINCT Traffic_Level
FROM food_delivery_raw;

SELECT DISTINCT Delivery_Priority
FROM food_delivery_raw;
	
## Date Conversion and Logical Inconsistency

SELECT Order_Date
FROM food_delivery_raw
LIMIT 10;

SELECT
	Order_Date,
    STR_TO_DATE(Order_Date, '%Y-%m-%d') AS converted_date
FROM food_delivery_raw;

## Check whether the day matches the date

SELECT
	Order_ID,
    Order_Date,
    Day_of_Week
FROM food_delivery_raw
WHERE Day_of_Week <>
	DAYNAME(STR_TO_DATE(Order_Date, '%Y-%m-%d'));
    
## Check the weekend indicator

SELECT
	Order_ID,
    Order_Date,
    Day_of_Week,
    Is_Weekend
FROM food_delivery_raw
WHERE Is_weekend <>
	CASE
		WHEN DAYNAME(STR_TO_DATE(Order_Date,'%Y-%m-%d'))
			IN ('Saturday','Sunday')
		THEN 1
        ELSE 0
	END;
   
## Create Cleaned Table

CREATE TABLE food_delivery_cleaned AS
SELECT
	TRIM(Order_ID) AS Order_ID,
    STR_TO_DATE(TRIM(Order_Date),'%Y-%m-%d') AS Order_Date,
    Order_Hour,
    TRIM(Day_of_Week) AS Day_of_Week,
    Is_Weekend,
    Is_Festival,
    TRIM(Weather) AS Weather,
    TRIM(Pickup_Zone) As Pickup_Zone,
    TRIM(Dropoff_Zone) AS Dropoff_Zone,
    TRIM(Vehicle_Type) AS Vehicle_Type,
    Rider_Experience_Years,
    Rider_Rating,
    Restaurant_Rating,
    TRIM(Cuisine_Type) AS Cuisine_Type,
    Order_Items,
    TRIM(Restaurant_Load) AS Restaurant_Load,
    Preparation_Time_Min,
    Road_Distance_km,
    TRIM(Delivery_Distance_Category) AS Delivery_Distance_Category,
    TRIM(Traffic_Level) AS Traffic_Level,
    Number_of_Signals,
    Average_Speed_kmph,
    TRIM(Delivery_Priority) AS Delivery_Priority,
    Time_taken_min
FROM food_delivery_raw;

SELECT
	COUNT(*) AS count
FROM food_delivery_cleaned;

DESCRIBE food_delivery_cleaned;