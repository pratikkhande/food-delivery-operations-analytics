# Food Delivery Operations & Performance Analytics

**End-to-End Data Analytics Project | MySQL | Power BI | DAX**

An end-to-end analysis of 50,000 synthetic food delivery orders to identify delivery delays, operational bottlenecks, demand patterns and opportunities to improve delivery performance.

The project covers data validation, data cleaning, feature engineering, exploratory data analysis, business analysis, KPI development and interactive dashboard creation.

---

## 1. Project Overview

Food delivery businesses face operational challenges such as fluctuating customer demand, traffic congestion, adverse weather conditions, restaurant preparation delays and inefficient resource allocation.

This project analyses delivery operations to understand the factors associated with delivery performance and provide data-driven recommendations for operational improvement.

| Project Information | Details |
|---------------------|---------|
| Domain | Food Delivery & Logistics |
| Dataset Size | 50,000 Orders |
| Original Features | 24 |
| Engineered Features | 8 |
| Analysis Period | January – December 2025 |
| Database | MySQL |
| Visualization Tool | Power BI |
| Dashboard Pages | 3 |
| Dataset Type | Synthetic |

---

## 2. Business Objectives

- Evaluate overall delivery efficiency and service performance.
- Identify peak order periods and customer demand patterns.
- Measure on-time and late delivery performance.
- Analyse the relationship between traffic, weather and delivery delays.
- Evaluate rider experience and vehicle performance.
- Identify high-risk delivery zones.
- Examine restaurant workload and preparation time.
- Detect unusual delivery durations.
- Recommend operational improvements based on analytical findings.

---

## 3. Tools & Technologies

| Tool | Application |
|------|-------------|
| MySQL | Data cleaning, validation, transformation and business analysis |
| SQL | Aggregations, conditional logic, data segmentation and KPI calculations |
| Power BI | Data modelling, interactive dashboards and visualization |
| DAX | KPI measures and performance calculations |
| GitHub | Project documentation and version control |

---

## 4. Project Workflow

Raw Data → Data Validation → Data Cleaning → Feature Engineering → Exploratory Data Analysis → Business Analysis → Data Modelling → Dashboard Development → Business Recommendations

---

## 5. Data Cleaning & Validation

The raw dataset was imported into MySQL and processed before performing business analysis.

Key activities included:

- Examining dataset structure and data types.
- Checking for missing and duplicate records.
- Validating numerical and categorical values.
- Reviewing data consistency and logical relationships.
- Creating a separate cleaned dataset.
- Verifying record counts after transformation.

**Raw Table:** `food_delivery_raw`

**Cleaned Table:** `food_delivery_cleaned`

**Database:** `food_delivery_analysis`

[View Data Cleaning SQL Script](03_SQL_Queries/01_Data_Validation_and_Cleaning.sql)

---

## 6. Feature Engineering

Eight additional features were created to support operational and performance analysis.

| Feature | Business Purpose |
|---------|------------------|
| Order_Month | Monthly demand analysis |
| Order_Month_Number | Chronological month sorting |
| Time_Slot | Identification of peak demand periods |
| Day_Type | Weekday and weekend comparison |
| Rider_Experience_Category | Rider experience segmentation |
| Delivery_Target_Min | Distance-based delivery performance benchmark |
| Delivery_Status | On-time and late delivery classification |
| Delay_Minutes | Measurement of delivery delays |

### Delivery Performance Benchmarks

Distance-based delivery targets were defined for the purpose of this analysis.

| Distance Category | Target Delivery Time |
|-------------------|----------------------|
| Short Distance | 40 Minutes |
| Medium Distance | 50 Minutes |
| Long Distance | 90 Minutes |

These benchmarks are analytical assumptions and do not represent official company service-level agreements.

[View Feature Engineering SQL Script](03_SQL_Queries/02_Feature_Engineering.sql)

---

## 7. Key Performance Indicators

| KPI | Result |
|-----|-------:|
| Total Orders | 50,000 |
| Average Delivery Time | 83.87 Min |
| On-Time Deliveries | 31,960 |
| Late Deliveries | 18,040 |
| On-Time Delivery Rate | 63.92% |
| Late Delivery Rate | 36.08% |
| Average Delay Among Late Orders | 31.77 Min |
| Average Rider Rating | 3.95 |
| Unusual Deliveries | 2,953 |
| Unusual Delivery Rate | 5.91% |

### KPI Definitions

- **On-Time Delivery Rate:** Percentage of orders delivered within their assigned delivery target.
- **Late Delivery Rate:** Percentage of orders exceeding their assigned delivery target.
- **Average Delay:** Average number of minutes beyond the delivery target among late orders.
- **Unusual Delivery Rate:** Percentage of orders with delivery durations exceeding their distance category's average by more than two population standard deviations.

---

## 8. SQL Business Analysis

The following business areas were investigated using MySQL.

| Analysis Area | Business Question |
|---------------|-------------------|
| Overall Performance | How efficiently are orders being delivered? |
| Monthly Trends | How does order demand change throughout the year? |
| Peak Order Periods | Which time periods experience the highest demand? |
| Weekly Patterns | How does demand vary across weekdays and weekends? |
| Traffic Conditions | How is traffic congestion associated with delivery delays? |
| Weather Conditions | Which weather conditions present higher delivery risks? |
| Pickup Zones | Which locations experience higher delivery delays? |
| Rider Experience | How does performance vary across rider experience levels? |
| Vehicle Type | How does delivery performance vary by vehicle? |
| Delivery Distance | How does distance relate to delivery efficiency? |
| Restaurant Workload | How does restaurant workload relate to delivery performance? |
| Preparation Time | How is preparation time associated with delivery delays? |
| Unusual Deliveries | Which orders show unusually long delivery durations? |

[View Business Analysis SQL Script](03_SQL_Queries/03_Business_Analysis.sql)

---

## 9. Power BI Dashboard

The Power BI report consists of three interactive dashboard pages designed to support different operational decisions.

### Dashboard 1 – Executive Overview

Provides a high-level overview of delivery performance, order volume and major operational KPIs.

**Focus Areas:**

- Overall delivery performance
- Monthly order trends
- On-time and late delivery rates
- Demand distribution
- Delivery efficiency

![Executive Overview](05_Dashboard_Screenshots/01_Executive_Overview.png)

---

### Dashboard 2 – Operational Analysis

Examines operational factors associated with delivery efficiency and resource utilization.

**Focus Areas:**

- Peak demand periods
- Rider experience
- Vehicle performance
- Delivery distance
- Restaurant workload
- Preparation time

![Operational Analysis](05_Dashboard_Screenshots/02_Operational_Analysis.png)

---

### Dashboard 3 – Delay & Risk Analysis

Identifies delivery risk patterns and operational conditions associated with higher delays.

**Focus Areas:**

- Late delivery rate
- Average delivery delay
- Traffic-related risks
- Weather-related risks
- High-risk pickup zones
- Unusual delivery durations

![Delay and Risk Analysis](05_Dashboard_Screenshots/03_Delay_and_Risk_Analysis.png)

---

### Dashboard Features

- Interactive slicers
- Dynamic KPI cards
- DAX measures
- Cross-filtering
- Synchronized filters
- Bookmark-based navigation
- Show and hide filter panels
- Reset filter functionality
- Multi-page dashboard navigation
- Conditional formatting

[Access Power BI Dashboard Files](04_Power_BI/)

---

## 10. Key Business Insights

### 1. Delivery Performance

- 36.08% of total orders exceeded their delivery targets.
- 18,040 orders were classified as late deliveries.
- Late orders exceeded their targets by an average of 31.77 minutes.

### 2. Peak Demand Period

- Evening hours recorded 17,281 orders.
- This represented 34.56% of total order volume.
- Evening demand presents an opportunity for targeted rider allocation.

### 3. Monthly Demand

- March recorded the highest monthly order volume with 4,335 orders.
- The late delivery rate during March was 37.79%.

### 4. Traffic-Related Risk

- Severe traffic conditions recorded a late delivery rate of 87.98% across 524 orders.
- This indicates a substantially higher delivery risk compared with the overall late delivery rate.

### 5. Weather-Related Risk

- Storm conditions recorded a late delivery rate of 69.39%.
- Adverse weather conditions were associated with higher delivery risk.

### 6. Pickup Zone Performance

- The Central Business District (CBD) recorded 5,276 orders.
- The zone experienced a late delivery rate of 47.98%.
- Its late delivery rate was 11.90 percentage points above the overall rate.

### 7. Unusual Delivery Performance

- 2,953 deliveries were classified as statistically unusual.
- These represented 5.91% of total orders and warrant further investigation.

---

## 11. Business Recommendations

| Business Challenge | Recommended Action |
|--------------------|--------------------|
| High late delivery rate | Monitor delivery targets and investigate recurring delay patterns |
| Evening demand concentration | Schedule additional rider capacity during peak hours |
| Severe traffic congestion | Introduce traffic-aware routing and dynamic delivery estimates |
| Adverse weather | Adjust estimated delivery times and prioritize rider safety |
| High-risk pickup zones | Review zone-specific rider allocation and dispatch strategies |
| Restaurant preparation delays | Improve coordination between restaurant preparation and rider dispatch |
| Unusual delivery durations | Implement exception monitoring and investigate operational outliers |

These recommendations are based on observed patterns in the dataset. Their actual business impact would require implementation and further evaluation.

---

## 12. Repository Structure

    food-delivery-operations-analytics/
    │
    ├── 01_Raw_Data/
    │   └── Food_Delivery_Time_Prediction.csv
    │
    ├── 02_Cleaned_Data/
    │   └── food_delivery_cleaned.csv
    │
    ├── 03_SQL_Queries/
    │   ├── 01_Data_Validation_and_Cleaning.sql
    │   ├── 02_Feature_Engineering.sql
    │   └── 03_Business_Analysis.sql
    │
    ├── 04_Power_BI/
    │   └── Food_Delivery_Operations.pbix
    │
    ├── 05_Dashboard_Screenshots/
    │   ├── 01_Executive_Overview.png
    │   ├── 02_Operational_Analysis.png
    │   └── 03_Delay_and_Risk_Analysis.png
    │
    ├── 06_Documentation/
    │   └── Food_Delivery_Project_Report.pdf
    │
    └── README.md

---

## 13. How to Reproduce the Project

### Prerequisites

- MySQL Server
- MySQL Workbench
- Microsoft Power BI Desktop

### Step 1 – Download the Repository

Download the repository as a ZIP file and extract it locally.

### Step 2 – Set Up the Database

Create or select the following MySQL database:

`food_delivery_analysis`

Import the raw CSV dataset from the `01_Raw_Data` folder into the `food_delivery_raw` table.

### Step 3 – Execute SQL Scripts

Run the SQL scripts in the following order:

1. [Data Validation and Cleaning](03_SQL_Queries/01_Data_Validation_and_Cleaning.sql)
2. [Feature Engineering](03_SQL_Queries/02_Feature_Engineering.sql)
3. [Business Analysis](03_SQL_Queries/03_Business_Analysis.sql)

### Step 4 – Explore the Power BI Dashboard

- Open the Power BI report from the `04_Power_BI` folder.
- Update local data source settings if required.
- Refresh the dataset after configuring the data source.
- Explore the interactive dashboards using slicers and navigation buttons.

Alternatively, review the dashboard screenshots without installing Power BI Desktop.

---

## 14. Project Documentation

The consolidated project report provides additional information about the analytical methodology, performance metrics, business findings and operational recommendations.

[View Complete Project Report](06_Documentation/Food_Delivery_Project_Report.pdf)

---

## 15. Skills Demonstrated

### SQL & Data Analysis

- Data cleaning and validation
- Data transformation
- Feature engineering
- Aggregate functions
- Conditional statements
- CASE WHEN expressions
- Date and time functions
- Grouping and filtering
- Statistical analysis
- Business KPI calculations

### Power BI & Data Visualization

- Data modelling
- DAX measures
- KPI development
- Interactive dashboard design
- Bookmarks and navigation
- Slicer synchronization
- Conditional formatting
- Data storytelling

### Business Analytics

- Operational performance analysis
- Root cause investigation
- Demand pattern analysis
- Risk identification
- Business insight generation
- Data-driven recommendations

---

## 16. Dataset Source & Attribution

**Dataset:** Food Delivery Time Prediction Dataset

**Dataset Creator:** Dharmendra Pandit

**Source:** Kaggle

**License:** Apache License 2.0

[View Original Dataset on Kaggle](https://www.kaggle.com/datasets/dharmendrapandit12/food-delivery-time-prediction-dataset)

[View Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0)

The original dataset is synthetic and is used for educational and portfolio purposes.

The cleaned dataset has been modified through data validation, cleaning and feature engineering. All analytical calculations, delivery benchmarks, dashboards and recommendations were developed as part of this project.

---

## 17. Limitations

- The dataset is synthetic and does not represent actual company operations.
- Delivery targets are defined analytical assumptions.
- Observed relationships do not establish causation.
- Statistical outliers are not necessarily operational failures.
- Recommendations have not been tested in a live business environment.

---

## 18. Author

**Pratik Khande**

Aspiring Data Analyst | SQL | Power BI | Tableau | Advanced Excel

[GitHub Profile](https://github.com/pratikkhande)
