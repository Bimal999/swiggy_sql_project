# 🍔 Swiggy Data Warehouse & Business Analysis using PostgreSQL

## 📌 Project Overview

This project demonstrates an end-to-end **Data Warehousing and Business Analytics** workflow using PostgreSQL.

The raw Swiggy dataset contains information about:

- Orders
- Restaurants
- Locations
- Categories
- Dishes
- Prices
- Ratings
- Order Dates

The project transforms raw transactional data into an analytics-ready **Star Schema Data Warehouse** and performs business analysis to generate actionable insights.

---

## 🎯 Objectives

- Clean and validate raw data
- Remove duplicates and handle missing values
- Design a Star Schema Data Warehouse
- Create Fact and Dimension tables
- Build ETL pipelines using SQL
- Generate business KPIs
- Perform deep-dive business analysis

---

## 🏗️ Data Warehouse Architecture

### Star Schema

```text
                    Dim_Date
                        |
                        |
Dim_Location ---- Fact_Swiggy_Order ---- Dim_Restaurant
                        |
                        |
                 Dim_Category
                        |
                        |
                    Dim_Dish
```

---

## 📂 Database Schema

### Fact Table

#### fact_swiggy_order

| Column |
|----------|
| order_id |
| date_id |
| price |
| rating |
| ratingcount |
| location_id |
| restaurant_id |
| category_id |
| dish_id |

---

### Dimension Tables

#### dim_date

Stores date-related attributes:

- Full Date
- Year
- Month
- Month Name
- Quarter
- Day
- Week

#### dim_location

Stores location details:

- State
- City
- Location

#### dim_restaurant

Stores restaurant information.

#### dim_category

Stores food categories.

#### dim_dish

Stores dish names.

---

## 🧹 Data Cleaning & Validation

### Null Value Check

Performed null analysis across all columns.

### Blank Value Detection

Identified empty records in:

- State
- City
- Restaurant Name
- Location
- Category
- Dish Name

### Duplicate Detection

Used aggregation to identify duplicate records.

### Duplicate Removal

Implemented:

```sql
ROW_NUMBER() OVER(...)
```

to remove duplicate rows safely.

---

## ⚙️ ETL Process

### Step 1: Create Dimension Tables

Created:

- dim_date
- dim_location
- dim_restaurant
- dim_category
- dim_dish

### Step 2: Populate Dimensions

Loaded unique values from raw Swiggy dataset.

Example:

```sql
INSERT INTO dim_dish(dishname)
SELECT DISTINCT dishname
FROM swiggy;
```

### Step 3: Create Fact Table

Established relationships using foreign keys.

### Step 4: Load Fact Data

Mapped dimension keys and loaded transactional records into the fact table.

---

## 📊 Key Performance Indicators (KPIs)

### Total Orders

```sql
SELECT COUNT(*) AS total_orders
FROM fact_swiggy_order;
```

### Total Revenue

```sql
SELECT
ROUND(SUM(price::numeric)/1000000,2)
FROM fact_swiggy_order;
```

### Average Dish Price

```sql
SELECT
ROUND(AVG(price::numeric),2)
FROM fact_swiggy_order;
```

### Average Rating

```sql
SELECT
ROUND(AVG(rating::numeric),0)
FROM fact_swiggy_order;
```

---

## 📈 Business Analysis

### Monthly Order Trends

Analyzed order volume by:

- Year
- Month
- Month Name

### Quarterly Trends

Measured order growth across quarters.

### Orders by Day of Week

Identified peak ordering days.

### Top 10 Cities by Order Volume

Ranked cities based on total orders.

### Top 10 Cities by Revenue

Identified highest revenue-generating cities.

### Revenue Contribution by State

Analyzed state-wise revenue distribution.

### Top Restaurants by Orders

Ranked restaurants based on order volume.

### Top Dishes by Orders

Identified the most popular dishes.

### Cuisine Performance Analysis

Evaluated:

- Total Orders
- Average Ratings

for each dish.

### Price Range Analysis

Segmented orders into:

| Price Range |
|-------------|
| Below 100 |
| 100 - 199 |
| 200 - 299 |
| 300 - 399 |
| 400 - 499 |
| Above 500 |

and analyzed demand across price categories.

---

## 🛠️ SQL Concepts Used

### Joins

- INNER JOIN

### Aggregate Functions

- COUNT()
- SUM()
- AVG()

### Window Functions

- ROW_NUMBER()

### Date Functions

- EXTRACT()
- TO_CHAR()

### Conditional Logic

- CASE WHEN

### Data Type Conversion

- CAST()
- PostgreSQL (::)

### Data Modeling

- Primary Keys
- Foreign Keys
- Star Schema Design

---

## 🚀 Key Insights Generated

- Monthly and quarterly order trends
- Best-performing cities
- Highest revenue markets
- Most popular dishes
- Top-performing restaurants
- Revenue contribution by state
- Customer preferences across price segments

---

## 💻 Technologies Used

- PostgreSQL
- SQL
- Data Warehousing
- ETL
- Star Schema Modeling
- Business Analytics

---

## 📁 Project Structure

```text
├── Swiggy Dataset
├── Data Cleaning SQL
├── Data Warehouse Schema
│   ├── Fact Table
│   └── Dimension Tables
├── ETL Scripts
├── KPI Queries
├── Business Analysis Queries
└── README.md
```

---

## 👨‍💻 Author

**Bimal Pokharel**

Aspiring Data Analyst passionate about:

- SQL
- PostgreSQL
- Data Analytics
- Data Warehousing
- Power BI

### Connect With Me

- LinkedIn: https://www.linkedin.com/in/bimal-khanal-bk7/
- GitHub: https://github.com/Bimal999

---

⭐ If you found this project useful, please consider giving it a star!
