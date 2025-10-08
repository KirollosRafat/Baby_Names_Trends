
# Most Popular Girls' Name
SELECT `name` , SUM(Births) AS total_births
FROM `names`
WHERE Gender = 'F'
GROUP BY 1 
ORDER BY 2 DESC
LIMIT 1;

SELECT `name` , SUM(Births) AS total_births
FROM `names`
WHERE Gender = 'M'
GROUP BY 1 
ORDER BY 2 DESC
LIMIT 1;

-- Jessica is the most popular girls' name and Michael is the most popular boy's name

#############################---------------------------------------############################

# For Each year, TOP 3 Most Popular girls' name and boy

WITH top_table AS (

WITH popularity_tracking AS (
SELECT Year,Name,SUM(Births) AS total_births
FROM names
WHERE Gender = 'F'
GROUP BY 1,2
)
SELECT *, DENSE_RANK() OVER(PARTITION BY Year ORDER BY total_births DESC) AS ranking
FROM popularity_tracking
)
SELECT * FROM top_table 
WHERE ranking <= 3;


WITH top_table AS (

WITH popularity_tracking AS (
SELECT Year,Name,SUM(Births) AS total_births
FROM names
WHERE Gender = 'M'
GROUP BY 1,2
)
SELECT *, DENSE_RANK() OVER(PARTITION BY Year ORDER BY total_births DESC) AS ranking
FROM popularity_tracking
)
SELECT * FROM top_table 
WHERE ranking <= 3;

#####################-------------------#############################

# Popularity By Each Region 

-- Total Number of Babies in Each Region
SELECT Region,SUM(Births) AS total_births_per_region
FROM names
JOIN regions
	ON names.State = regions.State
GROUP BY Region;    

-- Top 3 Most Popular Names (boys, girls) By Each Region  

WITH regions_tracking AS (
SELECT Region,Gender,Name,SUM(Births) AS total_births_per_region, dense_rank() OVER(PARTITION BY Region ORDER BY SUM(Births) DESC) AS ranking
FROM names
JOIN regions
	ON names.State = regions.State
WHERE Gender = 'F'    
GROUP BY Region,Gender,Name
)
SELECT *
FROM  regions_tracking
WHERE ranking <= 3;

WITH regions_tracking AS (
SELECT Region,Gender,Name,SUM(Births) AS total_births_per_region, dense_rank() OVER(PARTITION BY Region ORDER BY SUM(Births) DESC) AS ranking
FROM names
JOIN regions
	ON names.State = regions.State
WHERE Gender = 'M'    
GROUP BY Region,Gender,Name
)
SELECT *
FROM  regions_tracking
WHERE ranking <= 3;

###################-----------------------------######################

## Unique Names Exploartion

SELECT n.Name, SUM(n.Births) AS total_births
FROM names n
WHERE n.Gender IN ('M', 'F')
GROUP BY n.Name
HAVING COUNT(DISTINCT n.Gender) = 2
ORDER BY total_births DESC
LIMIT 10;

# Region with the Highest 'Chris' name percentage 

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
ORDER BY chris_pct ASC
LIMIT 1;
# CA has the highest percent of people named Chris