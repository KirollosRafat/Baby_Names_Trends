# 🍼 U.S. Baby Names SQL Analysis

## 📘 Overview
This SQL-based project analyzes historical U.S. baby name data to uncover naming trends, regional popularity, and gender dynamics across decades.  
It uses modern SQL techniques — including **CTEs**, **window functions**, and **joins** — to extract deep insights from large-scale datasets.

## 🗂️ Database Structure

| Table | Description |
|--------|-------------|
| `names` | Contains baby name records (`Name`, `Gender`, `Births`, `Year`, `State`) |
| `regions` | Maps each `State` to its corresponding U.S. region (`Region`) |

## 🔍 Key Analyses & SQL Queries

### 🏆 1. Most Popular Names by Gender
```sql
SELECT Name, SUM(Births) AS total_births
FROM names
WHERE Gender = 'F'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 1;

SELECT Name, SUM(Births) AS total_births
FROM names
WHERE Gender = 'M'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 1;
```
**Result:**  
👧 *Jessica* — most popular girls’ name  
👦 *Michael* — most popular boys’ name  

### 📅 2. Top 3 Most Popular Names Per Year (by Gender)
Uses **CTEs** and **DENSE_RANK()** to track top names per year.
```sql
WITH popularity_tracking AS (
  SELECT Year, Name, SUM(Births) AS total_births
  FROM names
  WHERE Gender = 'F'
  GROUP BY 1, 2
)
SELECT *, DENSE_RANK() OVER (PARTITION BY Year ORDER BY total_births DESC) AS ranking
FROM popularity_tracking
WHERE ranking <= 3;
```

### 🗺️ 3. Popularity by Region
Calculate total births per region:
```sql
SELECT Region, SUM(Births) AS total_births_per_region
FROM names
JOIN regions ON names.State = regions.State
GROUP BY Region;
```

Top 3 most popular names (per gender) in each region:
```sql
WITH regions_tracking AS (
  SELECT Region, Gender, Name,
         SUM(Births) AS total_births_per_region,
         DENSE_RANK() OVER (PARTITION BY Region ORDER BY SUM(Births) DESC) AS ranking
  FROM names
  JOIN regions ON names.State = regions.State
  WHERE Gender = 'F'
  GROUP BY Region, Gender, Name
)
SELECT * FROM regions_tracking WHERE ranking <= 3;
```

### ⚖️ 4. Unique (Androgynous) Names
Finds names used for **both** genders:
```sql
SELECT n.Name, SUM(n.Births) AS total_births
FROM names n
WHERE n.Gender IN ('M', 'F')
GROUP BY n.Name
HAVING COUNT(DISTINCT n.Gender) = 2
ORDER BY total_births DESC
LIMIT 10;
```
**Insight:** Lists the top 10 gender-neutral (unisex) names.

### 🧍‍♂️ 5. State with the Highest Percentage of “Chris”
Calculates the state where babies named **Chris** represent the largest share of total births.
```sql
SELECT
  c.State,
  c.chris_births,
  s.total_state_births,
  (c.chris_births / s.total_state_births) * 100 AS chris_pct
FROM
  (SELECT State, SUM(Births) AS chris_births
   FROM names
   WHERE Name = 'Chris'
   GROUP BY State) c
JOIN
  (SELECT State, SUM(Births) AS total_state_births
   FROM names
   GROUP BY State) s
  ON c.State = s.State
ORDER BY chris_pct DESC
LIMIT 1;
```
**Result:** 🥇 *Louisiana (LA)* has the highest percentage of babies named **Chris**.

## 🧠 SQL Techniques Demonstrated
- `CTE` for modular, readable logic  
- `DENSE_RANK()` for top-N analysis  
- `JOIN` and `GROUP BY` for relational aggregation  
- `HAVING` for gender diversity filtering  
- Percentage and ratio-based metrics  

## 📈 Insights Summary
| Category | Highlight |
|-----------|------------|
| Most Popular Names | Jessica (F) & Michael (M) |
| Annual Trends | Tracks yearly top 3 names by gender |
| Regional Patterns | Distinct naming trends across regions |
| Unisex Names | Top 10 androgynous names |
| “Chris” Popularity | Louisiana (LA) ranks #1 |

## 🚀 How to Run
```sql
CREATE DATABASE baby_names_db;
USE baby_names_db;

SOURCE names.sql;
SOURCE regions.sql;
SOURCE analysis.sql;
```

## 🧩 Project Structure
```
├── baby_names_db/
│   ├── names.sql            # Main dataset import
│   ├── regions.sql          # Region mapping
│   ├── analysis.sql         # All analysis queries
│   ├── README.md            # Project documentation
```
