USE food_delivery_analysis;
-- Run once after script 01. Use a dedicated session; close it if interrupted.
##Feature engineering means creating new, meaningful columns from existing data to 
## make business analysis easier and more effective.

SELECT
	*
FROM food_delivery_cleaned;

SELECT
    Order_Date,
    MONTHNAME(Order_Date) AS Order_Month
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Order_Month VARCHAR(15);

SET @previous_safe = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;
UPDATE food_delivery_cleaned
SET Order_Month = MONTHNAME(Order_Date);



## Create Order_Month_Number

SELECT
	Order_Date,
    Order_Month,
    MONTH(Order_Date) AS Order_Month_Number
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Order_Month_Number INT;

UPDATE food_delivery_cleaned
SET Order_Month_Number = MONTH(Order_Date);

SELECT
	Order_Date,
    Order_Month,
    Order_Month_Number
FROM food_delivery_cleaned;

## Create Time Slot

SELECT
	Order_Hour,
    CASE
		WHEN Order_Hour BETWEEN 6 AND 11 THEN 'Morning'
        WHEN Order_Hour BETWEEN 12 AND 16 THEN 'Afternoon'
        WHEN Order_Hour BETWEEN 17 AND 21 THEN 'Evening'
        ELSE 'NIGHT'
	END AS Time_Slot
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Time_Slot VARCHAR(15);

UPDATE food_delivery_cleaned
SET Time_Slot =
	CASE
		WHEN Order_Hour BETWEEN 6 AND 11 THEN 'Morning'
        WHEN Order_Hour BETWEEN 12 AND 16 THEN 'Afternoon'
        WHEN Order_Hour BETWEEN 17 AND 21 THEN 'Evening'
        ELSE 'Night'
	END;
    
SELECT
	Order_Hour,
    Time_Slot
FROM food_delivery_cleaned
LIMIT 10;

## Create Day Type


SELECT
	Day_of_Week,
    Is_Weekend,
    CASE
		WHEN Is_Weekend = 1 THEN 'Weekend'
        ELSE 'Weekday' 
	END AS Day_Type
FROM food_delivery_cleaned;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Day_Type VARCHAR(15);

UPDATE food_delivery_cleaned
SET Day_Type = IF(Is_Weekend = 1, 'Weekend', 'Weekday');
	
SELECT
	Day_of_Week,
    Is_Weekend,
    Day_Type
FROM food_delivery_cleaned
LIMIT 10;

SELECT
	Day_Type,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY Day_Type
ORDER BY Day_Type DESC;

## Create Rider Experience Category

SELECT
	*
FROM food_delivery_cleaned
LIMIT 10;

SELECT
	Rider_Experience_Years,
    CASE
		WHEN Rider_Experience_Years < 1 THEN 'Beginner'
        WHEN Rider_Experience_Years < 3 THEN 'Intermediate'
        ELSE 'Experienced'
	END AS Rider_Experienced_Category
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Rider_Experience_Category VARCHAR(20);

UPDATE food_delivery_cleaned
SET Rider_Experience_Category =
	CASE
		WHEN Rider_Experience_Years < 1 THEN 'Beginner'
        WHEN Rider_Experience_Years < 3 THEN 'Intermediate'
        ELSE 'Experienced' 
	END;
        
SELECT
	Rider_Experience_Category,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_Taken_min), 2) AS Avg_Delivery_Time
FROM food_delivery_cleaned
GROUP BY Rider_Experience_Category
ORDER BY Avg_Delivery_Time ASC;

## Create Delivery Target Minute

SELECT
	Delivery_Distance_Category,
    COUNT(*) AS Total_Orders,
    MIN(Road_Distance_km) AS Min_Distance,
    MAX(Road_Distance_km) AS Max_Distance,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time
FROM food_delivery_cleaned
GROUP BY Delivery_Distance_Category;

SELECT
	Order_ID,
    Delivery_Distance_Category,
    Time_taken_min,
    CASE 
		WHEN Delivery_Distance_Category = 'Short' THEN 40
        WHEN Delivery_Distance_Category = 'Medium' THEN 50
        WHEN Delivery_Distance_Category = 'Long' THEN 90
        ELSE NULL
	END AS Delivery_Target_Min
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Delivery_Target_Min INT;

UPDATE food_delivery_cleaned
SET Delivery_Target_Min =
	CASE
		WHEN Delivery_Distance_Category = 'Short' THEN 40
        WHEN Delivery_Distance_Category = 'Medium' THEN 50
        WHEN Delivery_Distance_Category= 'Long' THEN 90
		ELSE NULL 
	END;
    
SELECT
	Order_ID,
    Delivery_Distance_Category,
    Time_Taken_Min,
    Delivery_Target_Min
FROM food_delivery_cleaned
LIMIT 10;

SELECT
	COUNT(*) AS Missing_Targets
FROM food_delivery_cleaned
WHERE Delivery_Target_Min IS NULL;

## Create Delivery Status

SELECT
	Order_Id,
    Time_taken_min,
    Delivery_Target_Min,
    CASE
		WHEN Delivery_Target_Min IS NULL THEN ' Unknown'
        WHEN Time_taken_min <= Delivery_Target_Min THEN 'On Time'
        ELSE 'Late'
	END AS Delivery_Status
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Delivery_Status VARCHAR(10);

UPDATE food_delivery_cleaned
SET Delivery_Status = 
	CASE
		WHEN Delivery_Target_Min IS NULL THEN 'Unknown'
        WHEN Time_taken_min <= Delivery_Target_Min THEN 'On Time'
        ELSE 'Late' 
	END ;
    
SELECT
	Order_ID,
    Time_taken_min,
    Delivery_Target_Min,
    Delivery_Status
FROM food_delivery_cleaned
LIMIT 10;

SELECT
	Delivery_Status,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY Delivery_Status
ORDER BY Total_Orders DESC;

## Create Delay Minutes

SELECT
	Order_ID,
    TIme_taken_min,
    Delivery_Target_Min,
    GREATEST(
		TIME_taken_min - Delivery_Target_Min, 0
	) AS Delay_Minutes
FROM food_delivery_cleaned
LIMIT 10;

ALTER TABLE food_delivery_cleaned
ADD COLUMN Delay_Minutes INT;

UPDATE food_delivery_cleaned
SET Delay_Minutes = 
	GREATEST( 
		Time_taken_min - Delivery_Target_Min, 0);
        
SELECT
	Order_ID,
    Time_taken_min,
    Delivery_Target_Min,
    Delivery_Status,
    Delay_Minutes
FROM food_delivery_cleaned
LIMIT 10;

SELECT COUNT(*) AS Invalid_Delays
FROM food_delivery_cleaned
WHERE Delay_Minutes < 0
   OR Delay_Minutes IS NULL
   OR (Delivery_Status = 'On Time' AND Delay_Minutes <> 0)
   OR (Delivery_Status = 'Late' AND Delay_Minutes <= 0);
   
## FINAL Data Verification

## Verify Total Number of records 

SELECT COUNT(*) AS Total_Orders
FROM food_delivery_cleaned;

## Verify the total number of columns

SELECT COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'food_delivery_analysis'
AND TABLE_NAME = 'food_delivery_cleaned';

## Check Null Values

SELECT
    COUNT(*) - COUNT(Order_Month) AS Null_Month,
    COUNT(*) - COUNT(Order_Month_Number) AS Null_Month_Number,
    COUNT(*) - COUNT(Time_Slot) AS Null_Time_Slot,
    COUNT(*) - COUNT(Day_Type) AS Null_Day_Type,
    COUNT(*) - COUNT(Rider_Experience_Category) AS Null_Experience,
    COUNT(*) - COUNT(Delivery_Target_Min) AS Null_Target,
    COUNT(*) - COUNT(Delivery_Status) AS Null_Status,
    COUNT(*) - COUNT(Delay_Minutes) AS Null_Delay
FROM food_delivery_cleaned;

## Verify delivery status and delay consistency

SELECT
    COUNT(*) - COUNT(Order_Month) AS Null_Month,
    COUNT(*) - COUNT(Order_Month_Number) AS Null_Month_Number,
    COUNT(*) - COUNT(Time_Slot) AS Null_Time_Slot,
    COUNT(*) - COUNT(Day_Type) AS Null_Day_Type,
    COUNT(*) - COUNT(Rider_Experience_Category) AS Null_Experience,
    COUNT(*) - COUNT(Delivery_Target_Min) AS Null_Target,
    COUNT(*) - COUNT(Delivery_Status) AS Null_Status,
    COUNT(*) - COUNT(Delay_Minutes) AS Null_Delay
FROM food_delivery_cleaned;
SET SESSION sql_safe_updates = @previous_safe;
