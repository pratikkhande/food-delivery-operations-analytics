## Overall KPI Analysis

use food_delivery_analysis;

SELECT
	*
FROM food_delivery_cleaned;

## KPI 1 : Total Orders
SELECT
	COUNT(*) AS Total_Orders
FROM food_delivery_cleaned;

## KPI 2 : Average Delivery Time

SELECT
	ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time
FROM food_delivery_cleaned;

## KPI 3 : On Time Orders

SELECT
	COUNT(*) AS ON_Time_Orders
FROM food_delivery_cleaned
WHERE Delivery_Status = 'On Time';

## KPI 4 : Late Orders

SELECT
	COUNT(*) AS Late_Orders
FROM food_delivery_cleaned
WHERE Delivery_Status = 'Late';

## KPI 5 : On-Time Delivery Rate

SELECT
	ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'On Time' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS On_Time_Delivery_Rate
FROM food_delivery_cleaned;

## KPI 6 : Late Delivery Rate

SELECT
	ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate
FROM food_delivery_cleaned;

## KPI 7 : Average Delay Minutes

SELECT
	ROUND(AVG(Delay_Minutes), 2) AS Avg_Delay_Minutes
FROM food_delivery_cleaned
WHERE Delivery_Status = 'Late';

## KPI 8 : Average Rider Rating 

SELECT
	ROUND(AVG(Rider_Rating), 2) As Avg_Rider_Rating
FROM food_delivery_cleaned;

## Combine All KPI in Single Query

-- Overall KPI Summary

SELECT
    COUNT(*) AS Total_Orders,

    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,

    SUM(CASE
        WHEN Delivery_Status = 'On Time' THEN 1
        ELSE 0
    END) AS On_Time_Orders,

    SUM(CASE
        WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
    END) AS Late_Orders,

    ROUND(
        SUM(CASE
            WHEN Delivery_Status = 'On Time' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS On_Time_Delivery_Rate,

    ROUND(
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Rate,

    ROUND(
        AVG(CASE
            WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
        END), 2
    ) AS Avg_Delay_Minutes,

    ROUND(AVG(Rider_Rating), 2) AS Avg_Rider_Rating

FROM food_delivery_cleaned;

## Monthly Order Trend Analysis

SELECT
	YEAR(Order_Date) AS Order_Year,
    Order_Month_Number,
    Order_Month,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY 
	YEAR(Order_Date),
    Order_Month_Number,
    Order_Month
ORDER BY 
	Order_Year,
    Order_Month_Number;

## Monthly Delivery Performance Analysis

SELECT
    YEAR(Order_Date) AS Order_Year,
    Order_Month_Number,
    Order_Month,

    COUNT(*) AS Total_Orders,

    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,

    ROUND(
        SUM(CASE
            WHEN Delivery_Status = 'On Time' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS On_Time_Delivery_Rate,

    ROUND(
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Rate,

    ROUND(
        AVG(CASE
            WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
        END), 2
    ) AS Avg_Delay_Minutes

FROM food_delivery_cleaned

GROUP BY
    YEAR(Order_Date),
    Order_Month_Number,
    Order_Month

ORDER BY
    Order_Year,
    Order_Month_Number;
    
## Month-over-Month Growth Analysis
## Step A : Monthly Orders CTE

WITH Monthly_Orders AS
(
	SELECT
		YEAR(Order_Date) AS Order_Year,
        Order_Month_Number,
        Order_Month,
        COUNT(*) AS Total_Orders
	FROM food_delivery_cleaned
    GROUP BY 
		Year(Order_Date),
		Order_Month_Number,
        Order_Month
)
SELECT
	*
FROM Monthly_Orders
ORDER BY
	Order_Year,
    Order_Month_Number;
    
## Step B : LAG() Window Function

-- Business Question 3
-- Step B: Previous Month Orders using LAG()

WITH Monthly_Orders AS
(
    SELECT
        YEAR(Order_Date) AS Order_Year,
        Order_Month_Number,
        Order_Month,
        COUNT(*) AS Total_Orders
    FROM food_delivery_cleaned
    GROUP BY
        YEAR(Order_Date),
        Order_Month_Number,
        Order_Month
)

SELECT
    Order_Year,
    Order_Month_Number,
    Order_Month,
    Total_Orders,

    LAG(Total_Orders) OVER (
        ORDER BY Order_Year, Order_Month_Number
    ) AS Previous_Month_Orders

FROM Monthly_Orders

ORDER BY Order_Year, Order_Month_Number;

## Step C : Order Difference and MoM Growth

WITH Monthly_Orders AS
(
	SELECT
		YEAR(Order_Date) AS Order_Year,
        Order_Month_Number,
        Order_Month,
        COUNT(*) AS Total_Orders
	FROM food_delivery_cleaned
    GROUP BY 
		YEAR(Order_Date),
        Order_Month_Number,
        Order_Month
),
Previous_Month AS
(
	SELECT
		*,
        LAG(Total_Orders) OVER (
			ORDER BY Order_Year, Order_Month_Number
		) AS Previous_Month_Orders
	FROM Monthly_Orders
)
SELECT
	Order_Year,
    Order_Month_Number,
    Order_Month,
    Total_Orders,
    Previous_Month_Orders,
    Total_Orders - Previous_Month_Orders
		AS Order_Difference,
	ROUND(
		(Total_Orders - Previous_Month_Orders)
        * 100.0 / NULLIF(Previous_Month_Orders, 0),
        2
	) AS MoM_Growth_Percentage
FROM Previous_Month
Order By Order_Year, Order_Month_Number;

## Peak Order Hour Analysis
## Step A - Hourly order volume

SELECT
	Order_Hour,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY Order_Hour
ORDER BY Total_Orders DESC;

## Step B : Top 5 busiest Hour

SELECT
	Order_Hour,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY Order_Hour
ORDER BY Order_Hour DESC
LIMIT 5;

## Step C : Time Slot Analysis

SELECT
	Time_Slot,
    COUNT(*) AS Total_Orders,
    
    ROUND( 
		COUNT(*) * 100.0 /
        (SELECT
			COUNT(*)
		FROM food_delivery_cleaned),
        2
	) AS Order_Percentage

FROM food_delivery_cleaned
GROUP BY Time_Slot
ORDER BY Total_Orders DESC;

## Question 4 — Part B: Peak-Hour Delivery Performance
## Step D : Hourly Delivery Performance

SELECT
	Order_Hour,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Time_taken_min), 2)
		AS Avg_Delivert_Time,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' Then 1
        ELSE 0
	END) AS Late_Orders,
    
    ROUND(
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    
    ROUND(
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
	) AS Avg_Delay_Minutes

FROM food_delivery_cleaned

GROUP BY Order_Hour

ORDER BY Late_Delivery_Rate DESC;

## Step E : Delivery Performance by Time Slot

SELECT
	Time_Slot,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Time_taken_min), 2)
		AS Avg_Delivery_Time,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END ) AS Late_Orders,
    
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status ='Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
	) AS Avg_Delay_Minutes

FROM food_delivery_cleaned

GROUP BY Time_Slot

ORDER BY Late_Delivery_Rate DESC;

## Business Question 5 — Traffic Impact Analysis
## Step A : Indentify Traffic Category

SELECT
	Traffic_Level,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY Traffic_Level
ORDER BY Total_Orders DESC;

## Step B : Traffic Level Performance

SELECT
	Traffic_Level,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Time_taken_min), 2)
		AS Avg_Delivery_Time,
        
	ROUND(AVG(Average_Speed_kmph), 2)
		AS Avg_Speed,
        
	ROUND(AVG(Road_Distance_km), 2)
		AS Avg_Distance,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
	) AS Avg_Delay_Minutes
    
FROM food_delivery_cleaned

GROUP BY Traffic_Level

ORDER BY Late_Delivery_Rate DESC;

## Step C : Traffic and Distance Analysis

SELECT
	Delivery_Distance_Category,
    Traffic_Level,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Road_Distance_km), 2)
		AS Avg_Distance,
        
	ROUND(AVG(Average_Speed_kmph), 2)
		AS Avg_Speed,
        
	ROUND(AVG(Time_taken_min), 2)
		AS Avg_Delivery_Time,
        
	ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate
    
FROM food_delivery_cleaned

GROUP BY
	Delivery_Distance_Category,
    Traffic_Level
    
ORDER BY
	Delivery_Distance_Category,
    Late_Delivery_Rate DESC;
    
## Business Question 6 — Weather Impact Analysis

## Step A : Weather Distribution

SELECT
	Weather,
    COUNT(*) AS Total_Orders
FROM food_delivery_cleaned
GROUP BY Weather
ORDER BY Total_Orders DESC;

## Step B : Weather Performance Analysis

SELECT
	Weather,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Time_taken_min),2)
		AS Avg_Delivery_Time,
        
	ROUND(AVG(Average_Speed_kmph),2)
		AS Avg_Speed,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
	END) * 100.0 / COUNT(*),2
    ) AS Late_Delivery_Rate,
    
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
        ) AS Avg_Delay_Minutes
        
FROM food_delivery_cleaned

GROUP BY Weather

ORDER BY Late_Delivery_Rate DESC;

## Step C : Weather Performance vs Overall Benchmark

-- Step C: Weather Performance vs Overall Benchmark

WITH Weather_Performance AS
(
    SELECT
        Weather,
        COUNT(*) AS Total_Orders,

        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Late_Delivery_Rate

    FROM food_delivery_cleaned
    GROUP BY Weather
),

Overall_Performance AS
(
    SELECT
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Overall_Late_Rate

    FROM food_delivery_cleaned
)

SELECT
    Weather,
    Total_Orders,

    ROUND(Late_Delivery_Rate, 2)
        AS Late_Delivery_Rate,

    ROUND(Overall_Late_Rate, 2)
        AS Overall_Late_Rate,

    ROUND(
        Late_Delivery_Rate - Overall_Late_Rate, 2
    ) AS Performance_Gap,

    CASE
        WHEN Late_Delivery_Rate > Overall_Late_Rate
            THEN 'Below Average Performance'

        WHEN Late_Delivery_Rate < Overall_Late_Rate
            THEN 'Above Average Performance'

        ELSE 'Average Performance'
    END AS Performance_Status

FROM Weather_Performance
CROSS JOIN Overall_Performance

ORDER BY Performance_Gap DESC;	

## Business Question 7 — Pickup Zone Performance Analysis

## Step A : Zone-Level Performance

SELECT
	Pickup_Zone,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Time_taken_min), 2)
		AS Avg_Delivery_Time,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
	) AS Avg_Delay_Minutes

FROM food_delivery_cleaned

GROUP BY Pickup_Zone

ORDER BY Late_Delivery_Rate DESC;

## Step B : Rank pickup zones by order volume

WITH Zone_Orders AS
(
    SELECT
        Pickup_Zone,
        COUNT(*) AS Total_Orders
    FROM food_delivery_cleaned
    GROUP BY Pickup_Zone
)

SELECT
    Pickup_Zone,
    Total_Orders,

    RANK() OVER (
        ORDER BY Total_Orders DESC
    ) AS Order_Rank,

    DENSE_RANK() OVER (
        ORDER BY Total_Orders DESC
    ) AS Dense_Order_Rank

FROM Zone_Orders

ORDER BY Order_Rank, Pickup_Zone;

## Step C : Rank Zone Rating by Late Delivery Rate

WITH Zone_Performance AS
(
	SELECT
		Pickup_Zone,
        
        COUNT(*) AS Total_Orders,
        
        SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) AS Late_Orders,
        
        SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*)
			AS Late_Delivery_Rate
            
	FROM food_delivery_cleaned
    GROUP BY Pickup_Zone
)
SELECT
	Pickup_Zone,
    Total_Orders,
    Late_Orders,
    
    ROUND(Late_Delivery_Rate,2)
		AS Late_Delivery_Rate,
        
	DENSE_RANK() OVER (
		ORDER BY Late_Delivery_Rate DESC
	) AS Improvement_Priority_Rank
    
FROM Zone_Performance

ORDER BY Improvement_Priority_Rank,Pickup_Zone;
    
## Business Question 8 — Rider Experience Analysis

## Step A : Rider Experience Distribution

SELECT
	Rider_Experience_Category,
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Rider_Experience_Years),2)
		AS Avg_Experience_Years,
        
	ROUND( 
		COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM food_delivery_cleaned),
        2
	) AS Order_Percentage
    
FROM food_delivery_cleaned

GROUP BY Rider_Experience_Category

ORDER BY Avg_Experience_Years;

## Step B : Rider Experience Performance

SELECT
	Rider_Experience_Category,
    
    COUNT(*) AS Total_Orders,
    
    ROUND(AVG(Rider_Rating),2)
		AS Avg_Rider_Rating,
        
	ROUND(AVG(Time_taken_min),2)
		AS Avg_Delivery_Time,
        
	ROUND(AVG(Average_Speed_kmph),2)
		AS Avg_Speed,
        
	ROUND(AVG(Road_Distance_km),2)
		AS Avg_Distance,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
	) AS Avg_Delay_Minutes

FROM food_delivery_cleaned

GROUP BY Rider_Experience_Category

ORDER BY Late_Delivery_Rate DESC;

## Business Question 9: Vehicle Type and Distance Analysis
-- Step A: Vehicle Type Distribution

SELECT
	Vehicle_Type,
    COUNT(*) AS Total_Orders,
    
    ROUND( 
		COUNT(*) * 100.0 / 
        (SELECT COUNT(*) FROM food_delivery_cleaned),
        2
	) AS Order_Percentage
    
FROM food_delivery_cleaned

GROUP BY Vehicle_Type
ORDER BY Total_Orders DESC;

## Step B : Vehicle Type Performance Analysis

SELECT
	Vehicle_Type,
		
	COUNT(*) AS Total_Orders,
    ROUND(AVG(Road_Distance_km), 2)
		AS Avg_Distance,
	ROUND(AVG(Average_Speed_kmph),2)
		AS Avg_Speed,
	ROUND(AVG(Time_taken_min),2)
		AS Avg_Delivery_Time,
        
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status ='Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*),2
	) AS Late_Delivery_Rate,
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status ='Late' THEN 1
            ELSE 0
		END), 2 
	) AS Avg_Delay_Minutes
FROM food_delivery_cleaned
GROUP BY Vehicle_Type
ORDER BY Late_Delivery_Rate DESC;

-- Step C: Vehicle Performance by Distance Category

WITH Vehicle_Performance AS
(
    SELECT
        Delivery_Distance_Category,
        Vehicle_Type,

        COUNT(*) AS Total_Orders,

        ROUND(AVG(Road_Distance_km), 2)
            AS Avg_Distance,

        ROUND(AVG(Time_taken_min), 2)
            AS Avg_Delivery_Time,

        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Late_Delivery_Rate

    FROM food_delivery_cleaned

    GROUP BY
        Delivery_Distance_Category,
        Vehicle_Type
)

SELECT
    Delivery_Distance_Category,
    Vehicle_Type,
    Total_Orders,
    Avg_Distance,
    Avg_Delivery_Time,

    ROUND(Late_Delivery_Rate, 2)
        AS Late_Delivery_Rate,

    DENSE_RANK() OVER (
        PARTITION BY Delivery_Distance_Category
        ORDER BY Late_Delivery_Rate ASC
    ) AS Vehicle_Performance_Rank

FROM Vehicle_Performance

ORDER BY
    Delivery_Distance_Category,
    Vehicle_Performance_Rank;
    
-- Step D: Best Performing Vehicle by Distance

WITH Vehicle_Performance AS
(
    SELECT
        Delivery_Distance_Category,
        Vehicle_Type,

        COUNT(*) AS Total_Orders,

        ROUND(AVG(Time_taken_min), 2)
            AS Avg_Delivery_Time,

        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Late_Delivery_Rate

    FROM food_delivery_cleaned

    GROUP BY
        Delivery_Distance_Category,
        Vehicle_Type
),

Ranked_Vehicles AS
(
    SELECT
        *,

        DENSE_RANK() OVER (
            PARTITION BY Delivery_Distance_Category
            ORDER BY Late_Delivery_Rate ASC
        ) AS Performance_Rank

    FROM Vehicle_Performance
)

SELECT
    Delivery_Distance_Category,
    Vehicle_Type,
    Total_Orders,
    Avg_Delivery_Time,

    ROUND(Late_Delivery_Rate, 2)
        AS Late_Delivery_Rate,

    Performance_Rank

FROM Ranked_Vehicles

WHERE Performance_Rank = 1

ORDER BY Delivery_Distance_Category;

## Business Question 10 — Restaurant Load and Preparation Time Analysis

## Step A : Restauarant Load Distribution

SELECT
	Restaurant_Load,
    COUNT(*) AS Total_Orders,
    ROUND( 
		COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM food_delivery_cleaned),
        2
	) AS Order_Percentage
FROM food_delivery_cleaned
GROUP BY Restaurant_Load
ORDER BY Total_Orders;

## Step B : R Load Performance

SELECT
	Restaurant_Load,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Order_Items),2)
		AS Avg_Order_Items,
	ROUND(AVG(Preparation_Time_Min),2)
		AS Avg_Preparation_Time,
	ROUND(AVG(Time_taken_min),2)
		AS Avg_Delivery_Time,
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0 
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2
	) AS Avg_Delay_Minutes
FROM food_delivery_cleaned
GROUP BY Restaurant_Load
ORDER BY Avg_Preparation_Time DESC;

## Step C : Cuisine-Wise Preparation Analysis

SELECT
	Cuisine_Type,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Order_Items),2)
		AS Avg_Order_Items,
	ROUND(AVG(Preparation_Time_Min), 2)
		AS Avg_Preparation_Time,
	MIN(Preparation_Time_Min)
		AS Min_Preaparation_Time,
	MAX(Preparation_Time_Min)
		AS Max_Preaparation_Time,
	ROUND( 
		STDDEV_POP(Preparation_Time_Min),2
	) AS Preparation_Time_Variability
FROM food_delivery_cleaned
GROUP BY Cuisine_Type
ORDER BY Avg_Preparation_Time DESC;
        
## Business Question 11 — Weekday vs Weekend Analysis

## Step A : Weekday vs weekend order distribution

SELECT
	Day_Type,
    COUNT(*) AS Total_Orders,
    ROUND(
		COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM food_delivery_cleaned),
        2
	) AS Order_Percentage
    
FROM food_delivery_cleaned
GROUP BY Day_Type
ORDER BY Total_Orders DESC;

## Step B Average Daily Order Demand

SELECT
	Day_Type,
    COUNT(*) AS Total_Orders,
    COUNT(DISTINCT Order_Date)
		AS Total_Days,
	ROUND( 
		COUNT(*) / COUNT(DISTINCT Order_Date),
		2
	) AS Avg_Daily_Orders
FROM food_delivery_cleaned
GROUP BY Day_Type
ORDER BY Avg_Daily_Orders DESC;

## Step C : Weekday vs Weekend Delivery Performance

SELECT
	Day_Type,
    COUNT(*) AS Total_Orders,
    COUNT(DISTINCT Order_Date)
		AS Total_Days,
	ROUND( 
		COUNT(*) / COUNT(DISTINCT Order_Date), 2
	) AS Avg_Daily_Orders,
    ROUND(AVG(Preparation_Time_Min), 2)
		AS Avg_Preparation_Time,
	ROUND(AVG(Time_taken_min), 2)
		AS Avg_Delivery_Time,
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
		END), 2 
        ) AS Avg_Delay_Minutes
FROM food_delivery_cleaned
GROUP BY Day_Type
ORDER BY Late_Delivery_Rate DESC; 

## Step D : Day Of Week Performance Analysis

-- Step D: Day-of-Week Performance Analysis

SELECT
    Day_of_Week,

    COUNT(*) AS Total_Orders,

    COUNT(DISTINCT Order_Date)
        AS Total_Days,

    ROUND(
        COUNT(*) / COUNT(DISTINCT Order_Date), 2
    ) AS Avg_Daily_Orders,

    ROUND(AVG(Time_taken_min), 2)
        AS Avg_Delivery_Time,

    ROUND(
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Rate

FROM food_delivery_cleaned

GROUP BY Day_of_Week

ORDER BY FIELD(
    Day_of_Week,
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
);

## Business Question 12 — Zone-Level Operational Improvement Analysis

## Step A : Pickup and drop-off zone performance

SELECT
	Pickup_Zone,
    Dropoff_Zone,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Road_Distance_km),2)
		AS Avg_Distance,
	ROUND(AVG(Time_taken_min),2)
		AS Avg_Delivery_Time,
	SUM(CASE
		WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
	END) AS Late_Orders,
    ROUND( 
		SUM(CASE
			WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
		END) * 100.0 / COUNT(*), 2
	) AS Late_Delivery_Rate,
    ROUND( 
		AVG(CASE
			WHEN Delivery_Status = 'Late' THEN Delay_Minutes
		END),2
	) AS Avg_Delay_Minutes
FROM food_delivery_cleaned
GROUP BY Pickup_Zone, Dropoff_Zone
ORDER BY Late_Delivery_Rate DESC;

## Step B : Identify Problematic Zone Combinations

-- Step B: Identify Problematic Zone Combinations

SELECT
    Pickup_Zone,
    Dropoff_Zone,

    COUNT(*) AS Total_Orders,

    SUM(CASE
        WHEN Delivery_Status = 'Late' THEN 1
        ELSE 0
    END) AS Late_Orders,

    ROUND(
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Rate

FROM food_delivery_cleaned

GROUP BY
    Pickup_Zone,
    Dropoff_Zone

HAVING
    COUNT(*) >= 100
    AND Late_Delivery_Rate > 36.08

ORDER BY Late_Orders DESC;

## Step C: Operational Priority Classification

-- Step C: Operational Priority Classification

WITH Zone_Performance AS
(
    SELECT
        Pickup_Zone,
        Dropoff_Zone,
        COUNT(*) AS Total_Orders,

        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) AS Late_Orders,

        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Late_Delivery_Rate,

        AVG(CASE
            WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
        END) AS Avg_Delay

    FROM food_delivery_cleaned

    GROUP BY Pickup_Zone, Dropoff_Zone
),

Overall_Performance AS
(
    SELECT
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Overall_Late_Rate,

        AVG(CASE
            WHEN Delivery_Status = 'Late'
            THEN Delay_Minutes
        END) AS Overall_Avg_Delay

    FROM food_delivery_cleaned
)

SELECT
    Z.Pickup_Zone,
    Z.Dropoff_Zone,
    Z.Total_Orders,
    Z.Late_Orders,

    ROUND(Z.Late_Delivery_Rate, 2)
        AS Late_Delivery_Rate,

    ROUND(Z.Avg_Delay, 2)
        AS Avg_Delay,

    CASE
        WHEN Z.Total_Orders < 100
            THEN 'Insufficient Data'

        WHEN Z.Late_Delivery_Rate > O.Overall_Late_Rate
            AND Z.Avg_Delay > O.Overall_Avg_Delay
            THEN 'High Priority'

        WHEN Z.Late_Delivery_Rate > O.Overall_Late_Rate
            OR Z.Avg_Delay > O.Overall_Avg_Delay
            THEN 'Medium Priority'

        ELSE 'Low Priority'

    END AS Improvement_Priority

FROM Zone_Performance Z
CROSS JOIN Overall_Performance O

ORDER BY FIELD(
    Improvement_Priority,
    'High Priority',
    'Medium Priority',
    'Low Priority',
    'Insufficient Data'
), Z.Late_Orders DESC;

## Step D: Estimate Excess Late Orders

-- Step D: Estimate Excess Late Orders

WITH Zone_Performance AS
(
    SELECT
        Pickup_Zone,
        Dropoff_Zone,
        COUNT(*) AS Total_Orders,

        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) AS Late_Orders

    FROM food_delivery_cleaned

    GROUP BY Pickup_Zone, Dropoff_Zone
),

Overall_Performance AS
(
    SELECT
        SUM(CASE
            WHEN Delivery_Status = 'Late' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
            AS Overall_Late_Rate

    FROM food_delivery_cleaned
)

SELECT
    Z.Pickup_Zone,
    Z.Dropoff_Zone,
    Z.Total_Orders,
    Z.Late_Orders,

    ROUND(
        Z.Late_Orders * 100.0 / Z.Total_Orders, 2
    ) AS Late_Delivery_Rate,

    ROUND(O.Overall_Late_Rate, 2)
        AS Overall_Late_Rate,

    ROUND(
        Z.Total_Orders * O.Overall_Late_Rate / 100,
        0
    ) AS Expected_Late_Orders,

    ROUND(
        GREATEST(
            Z.Late_Orders -
            (Z.Total_Orders * O.Overall_Late_Rate / 100),
            0
        ), 0
    ) AS Excess_Late_Orders

FROM Zone_Performance Z
CROSS JOIN Overall_Performance O

WHERE Z.Total_Orders >= 100

ORDER BY Excess_Late_Orders DESC;

## Business Question 13 — Unusually Long Delivery Analysis

-- Step A: Deliveries Above Overall Average

SELECT
    Order_ID,
    Order_Date,
    Pickup_Zone,
    Dropoff_Zone,
    Traffic_Level,
    Weather,
    Road_Distance_km,
    Preparation_Time_Min,
    Time_taken_min,
    Delivery_Status

FROM food_delivery_cleaned

WHERE Time_taken_min >
(
    SELECT AVG(Time_taken_min)
    FROM food_delivery_cleaned
)

ORDER BY Time_taken_min DESC;

-- Step B: Distance-Specific Delivery Comparison
-- Optimized using CTE and JOIN

WITH Category_Average AS
(
    SELECT
        Delivery_Distance_Category,
        AVG(Time_taken_min) AS Avg_Delivery_Time

    FROM food_delivery_cleaned

    GROUP BY Delivery_Distance_Category
)

SELECT
    A.Order_ID,
    A.Delivery_Distance_Category,
    A.Road_Distance_km,
    A.Traffic_Level,
    A.Weather,
    A.Time_taken_min,
    ROUND(B.Avg_Delivery_Time, 2)
        AS Category_Avg_Time,
    A.Delivery_Status

FROM food_delivery_cleaned A

INNER JOIN Category_Average B

ON A.Delivery_Distance_Category =
   B.Delivery_Distance_Category

WHERE A.Time_taken_min > B.Avg_Delivery_Time

ORDER BY
    A.Delivery_Distance_Category,
    A.Time_taken_min DESC;
    
-- Step C: Identify Extremely Long Deliveries

WITH Category_Statistics AS
(
    SELECT
        Delivery_Distance_Category,

        AVG(Time_taken_min) AS Avg_Delivery_Time,

        STDDEV_POP(Time_taken_min)
            AS Standard_Deviation

    FROM food_delivery_cleaned

    GROUP BY Delivery_Distance_Category
)

SELECT
    A.Order_ID,
    A.Delivery_Distance_Category,
    A.Road_Distance_km,
    A.Traffic_Level,
    A.Weather,
    A.Preparation_Time_Min,
    A.Time_taken_min,

    ROUND(B.Avg_Delivery_Time, 2)
        AS Category_Avg_Time,

    ROUND(B.Standard_Deviation, 2)
        AS Standard_Deviation,

    ROUND(
        B.Avg_Delivery_Time +
        (2 * B.Standard_Deviation), 2
    ) AS Upper_Threshold,

    A.Delivery_Status

FROM food_delivery_cleaned A

INNER JOIN Category_Statistics B

ON A.Delivery_Distance_Category =
   B.Delivery_Distance_Category

WHERE A.Time_taken_min >
      B.Avg_Delivery_Time +
      (2 * B.Standard_Deviation)

ORDER BY A.Time_taken_min DESC;

-- Step D: Factors Associated with Extremely Long Deliveries

WITH Category_Statistics AS
(
    SELECT
        Delivery_Distance_Category,
        AVG(Time_taken_min) AS Avg_Delivery_Time,
        STDDEV_POP(Time_taken_min) AS Standard_Deviation

    FROM food_delivery_cleaned

    GROUP BY Delivery_Distance_Category
),

Delivery_Classification AS
(
    SELECT
        A.*,

        CASE
            WHEN A.Time_taken_min >
                 B.Avg_Delivery_Time +
                 (2 * B.Standard_Deviation)
            THEN 1
            ELSE 0
        END AS Extreme_Delivery_Flag

    FROM food_delivery_cleaned A

    INNER JOIN Category_Statistics B

    ON A.Delivery_Distance_Category =
       B.Delivery_Distance_Category
)

SELECT
    Traffic_Level,
    Weather,

    COUNT(*) AS Total_Orders,

    SUM(Extreme_Delivery_Flag)
        AS Extreme_Deliveries,

    ROUND(
        SUM(Extreme_Delivery_Flag) * 100.0 /
        COUNT(*), 2
    ) AS Extreme_Delivery_Rate,

    ROUND(AVG(Preparation_Time_Min), 2)
        AS Avg_Preparation_Time,

    ROUND(AVG(Road_Distance_km), 2)
        AS Avg_Distance,

    ROUND(AVG(Time_taken_min), 2)
        AS Avg_Delivery_Time,

    ROUND(
        AVG(CASE
            WHEN Extreme_Delivery_Flag = 1
            THEN Time_taken_min
        END), 2
    ) AS Avg_Extreme_Delivery_Time

FROM Delivery_Classification

GROUP BY Traffic_Level, Weather

ORDER BY Extreme_Delivery_Rate DESC;

USE food_delivery_analysis;

SELECT
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,
    SUM(Delivery_Status = 'On Time') AS On_Time_Orders,
    SUM(Delivery_Status = 'Late') AS Late_Orders,
    ROUND(100.0 * SUM(Delivery_Status = 'On Time')
        / COUNT(*), 2) AS On_Time_Rate,
    ROUND(100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2) AS Late_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time,
    ROUND(AVG(Rider_Rating), 2) AS Avg_Rider_Rating
FROM food_delivery_cleaned;

WITH Monthly_Data AS (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m') AS Month_Year,
        COUNT(*) AS Total_Orders,
        AVG(Time_taken_min) AS Avg_Delivery_Time
    FROM food_delivery_cleaned
    GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
),
Previous_Month AS (
    SELECT *,
        LAG(Total_Orders) OVER (
            ORDER BY Month_Year
        ) AS Previous_Month_Orders,
        LAG(Avg_Delivery_Time) OVER (
            ORDER BY Month_Year
        ) AS Previous_Month_Delivery_Time
    FROM Monthly_Data
)
SELECT
    Month_Year,
    Total_Orders,
    Previous_Month_Orders,
    ROUND(
        100.0 * (Total_Orders - Previous_Month_Orders)
        / NULLIF(Previous_Month_Orders, 0), 2
    ) AS MoM_Order_Growth_Pct,
    ROUND(Avg_Delivery_Time, 2) AS Avg_Delivery_Time,
    ROUND(
        100.0 * (Avg_Delivery_Time - Previous_Month_Delivery_Time)
        / NULLIF(Previous_Month_Delivery_Time, 0), 2
    ) AS MoM_Delivery_Time_Change_Pct
FROM Previous_Month
ORDER BY Month_Year;

SELECT
    Traffic_Level,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time
FROM food_delivery_cleaned
GROUP BY Traffic_Level
ORDER BY Avg_Delivery_Time DESC;

SELECT
    Weather,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time
FROM food_delivery_cleaned
GROUP BY Weather
ORDER BY Avg_Delivery_Time DESC;

SELECT
    Rider_Experience_Category,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,
    ROUND(AVG(Rider_Rating), 2) AS Avg_Rider_Rating,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time
FROM food_delivery_cleaned
GROUP BY Rider_Experience_Category
ORDER BY Avg_Delivery_Time DESC;

SELECT
    Delivery_Distance_Category,
    Vehicle_Type,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time
FROM food_delivery_cleaned
GROUP BY Delivery_Distance_Category, Vehicle_Type
ORDER BY
    FIELD(Delivery_Distance_Category,
        'Short', 'Medium', 'Long'),
    Avg_Delivery_Time DESC;
    
SELECT
    Restaurant_Load,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Preparation_Time_Min), 2)
        AS Avg_Preparation_Time,
    ROUND(AVG(Time_taken_min), 2)
        AS Avg_Delivery_Time,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time
FROM food_delivery_cleaned
GROUP BY Restaurant_Load
ORDER BY FIELD(Restaurant_Load, 'Low', 'Medium', 'High');

SELECT
    Pickup_Zone,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2) AS Avg_Delivery_Time,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(
        100.0 * SUM(Delivery_Status = 'On Time')
        / COUNT(*), 2
    ) AS On_Time_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time
FROM food_delivery_cleaned
GROUP BY Pickup_Zone
ORDER BY Avg_Delivery_Time DESC;

SELECT
    DATE_FORMAT(Order_Date, '%Y-%m') AS Month_Year,
    COUNT(*) AS Total_Orders,
    SUM(Delivery_Status = 'Late') AS Late_Orders,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate
FROM food_delivery_cleaned
GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
ORDER BY Month_Year;

SELECT
    Traffic_Level,
    COUNT(*) AS Total_Orders,
    SUM(Delivery_Status = 'Late') AS Late_Orders,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate
FROM food_delivery_cleaned
GROUP BY Traffic_Level
ORDER BY Late_Delivery_Rate DESC;

SELECT
    Weather,
    COUNT(*) AS Total_Orders,
    SUM(Delivery_Status = 'Late') AS Late_Orders,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate
FROM food_delivery_cleaned
GROUP BY Weather
ORDER BY Late_Delivery_Rate DESC;

WITH Distance_Stats AS (
    SELECT
        Delivery_Distance_Category,
        AVG(Time_taken_min) AS Avg_Time,
        STDDEV_POP(Time_taken_min) AS Std_Dev
    FROM food_delivery_cleaned
    GROUP BY Delivery_Distance_Category
),
Flagged_Orders AS (
    SELECT
        f.Delivery_Distance_Category,
        CASE
            WHEN f.Time_taken_min >
                 s.Avg_Time + (2 * s.Std_Dev)
            THEN 1
            ELSE 0
        END AS Unusual_Flag
    FROM food_delivery_cleaned f
    JOIN Distance_Stats s
        ON f.Delivery_Distance_Category =
           s.Delivery_Distance_Category
)
SELECT
    Delivery_Distance_Category,
    COUNT(*) AS Total_Orders,
    SUM(Unusual_Flag) AS Unusual_Orders,
    ROUND(
        100.0 * SUM(Unusual_Flag) / COUNT(*), 2
    ) AS Unusual_Delivery_Rate
FROM Flagged_Orders
GROUP BY Delivery_Distance_Category
ORDER BY FIELD(
    Delivery_Distance_Category,
    'Short', 'Medium', 'Long'
);

WITH Distance_Stats AS (
    SELECT
        Delivery_Distance_Category,
        AVG(Time_taken_min) AS Avg_Time,
        STDDEV_POP(Time_taken_min) AS Std_Dev
    FROM food_delivery_cleaned
    GROUP BY Delivery_Distance_Category
),
Flagged_Orders AS (
    SELECT
        f.*,
        CASE
            WHEN f.Time_taken_min >
                 s.Avg_Time + (2 * s.Std_Dev)
            THEN 1
            ELSE 0
        END AS Unusual_Flag
    FROM food_delivery_cleaned f
    JOIN Distance_Stats s
        ON f.Delivery_Distance_Category =
           s.Delivery_Distance_Category
)
SELECT
    Pickup_Zone,
    COUNT(*) AS Total_Orders,
    SUM(Delivery_Status = 'Late') AS Late_Orders,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / COUNT(*), 2
    ) AS Late_Delivery_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time,
    ROUND(
        100.0 * SUM(Unusual_Flag)
        / COUNT(*), 2
    ) AS Unusual_Delivery_Rate
FROM Flagged_Orders
GROUP BY Pickup_Zone
ORDER BY Late_Delivery_Rate DESC;

SELECT
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Time_taken_min), 2)
        AS Avg_Delivery_Time,
    SUM(Delivery_Status = 'On Time')
        AS On_Time_Orders,
    SUM(Delivery_Status = 'Late')
        AS Late_Orders,
    ROUND(
        100.0 * SUM(Delivery_Status = 'On Time')
        / NULLIF(COUNT(*), 0), 2
    ) AS On_Time_Rate,
    ROUND(
        100.0 * SUM(Delivery_Status = 'Late')
        / NULLIF(COUNT(*), 0), 2
    ) AS Late_Rate,
    ROUND(AVG(CASE
        WHEN Delivery_Status = 'Late'
        THEN Delay_Minutes
    END), 2) AS Avg_Delay_Time,
    ROUND(AVG(Rider_Rating), 2)
        AS Avg_Rider_Rating
FROM food_delivery_cleaned
WHERE Order_Date >= '2025-03-01'
    AND Order_Date < '2025-04-01'
    AND Weather = 'Rain'
    AND Traffic_Level = 'High'
    AND Pickup_Zone = 'CBD';
    
WITH Distance_Stats AS (
    SELECT
        Delivery_Distance_Category,
        AVG(Time_taken_min) AS Avg_Time,
        STDDEV_POP(Time_taken_min) AS Std_Dev
    FROM food_delivery_cleaned
    GROUP BY Delivery_Distance_Category
),
Flagged_Orders AS (
    SELECT
        f.*,
        CASE
            WHEN f.Time_taken_min >
                 s.Avg_Time + (2 * s.Std_Dev)
            THEN 1
            ELSE 0
        END AS Unusual_Flag
    FROM food_delivery_cleaned f
    JOIN Distance_Stats s
        ON f.Delivery_Distance_Category =
           s.Delivery_Distance_Category
)
SELECT
    COUNT(*) AS Total_Orders,
    SUM(Unusual_Flag) AS Unusual_Orders,
    ROUND(
        100.0 * SUM(Unusual_Flag)
        / NULLIF(COUNT(*), 0), 2
    ) AS Unusual_Delivery_Rate
FROM Flagged_Orders
WHERE Order_Date >= '2025-03-01'
    AND Order_Date < '2025-04-01'
    AND Weather = 'Rain'
    AND Traffic_Level = 'High'
    AND Pickup_Zone = 'CBD';