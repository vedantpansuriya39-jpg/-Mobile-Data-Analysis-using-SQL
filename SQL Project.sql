# Database Creation:
Create Database Mobile;
Use Mobile;

# Import Data In Your Selected Database:
# The Table name is not perfect rename them:
Rename table `moviedtset` to mobileset;

# Show ll columns from the mobile dataset:
Select * from mobileset ;

# Desc Table For Checking Data Type & Constarints:
Desc mobileset ;

# Change Column Name;
Alter table mobileset rename Column `Company Name` to `compname` ;
Alter table mobileset rename Column `Launched price (USA)` to `launprizeusa`;

# chnage multiple column name at once:
Alter table mobileset
Change `Model Name` modelname text,
Change `Mobile Weight` mobilweight text,
Change `Front Camera` froncame text,
Change `Back Camera` backcame text,
Change `Battery Capacity` battercapcit text,
Change `Screen Size` scrensiz text,
Change `Launched Price (Pakistan)` launprizepakis text,
Change `Launched Price (India)` launprizeind text,
Change `Launched Price (China)` launprizechin text,
Change `Launched Price (Dubai)` launprizedub text,
Change `Launched Year` launyer text;

# Add a new column for price in USD as number:
ALTER TABLE mobileset ADD Price_USD INT; 

# Basic SQL Queries:
# Display all Apple mobiles:
SELECT * FROM mobileset
WHERE `compname` = 'Apple';

# Display mobiles launched after 2021;
SELECT `modelname`, `launyer`
FROM mobileset
WHERE `launyer` > 2021;

#  Get unique mobile brands:
SELECT DISTINCT `compname` FROM mobileset;

# WHERE, LIMIT, ORDER BY:
# Top 5 most recent mobiles:
SELECT `modelname`, `launyer`
FROM mobileset
ORDER BY `launyer` DESC
LIMIT 5;

# Mobiles with more than 8GB RAM (Use CAST):
SELECT `modelname`, RAM
FROM mobileset
WHERE CAST(REPLACE(RAM, 'GB', '') AS UNSIGNED) > 8;

#  Mobiles that weigh less than 180g:
SELECT `modelname`, `mobilweight`
FROM mobileset
WHERE CAST(REPLACE(`mobilweight`, 'g', '') AS UNSIGNED) < 180;


# GROUP BY & Aggregate Functions:
# Count of mobiles per brand:
SELECT `compname`, COUNT(*) AS model_count
FROM mobileset
GROUP BY `compname`;

# Average price in INR per brand:
SELECT `compname`,
       AVG(CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED)) AS avg_inr_price
FROM mobileset
GROUP BY `compname`;

# Minimum and maximum screen size:
SELECT MIN(CAST(SUBSTRING_INDEX(`scrensiz`, ' ', 1) AS DECIMAL(3,1))) AS min_screen,
       MAX(CAST(SUBSTRING_INDEX(`scrensiz`, ' ', 1) AS DECIMAL(3,1))) AS max_screen
FROM mobileset;


# CASE Statements:
SELECT `modelname`,
       CASE
         WHEN CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) < 20000 THEN 'Budget'
         WHEN CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) BETWEEN 20000 AND 50000 THEN 'Mid-Range'
         ELSE 'Premium'
       END AS Price_Category
FROM mobileset;


#  String Functions:
# Trim processor name:
SELECT DISTINCT TRIM(Processor) AS Cleaned_Processor
FROM mobileset;

# Extract numeric screen size:
SELECT `modelname`, 
       CAST(SUBSTRING_INDEX(`scrensiz`, ' ', 1) AS DECIMAL(3,1)) AS screen_inches
FROM mobileset;

# Extract battery value:
SELECT `modelname`, 
       CAST(REPLACE(`battercapcit`, 'mAh', '') AS UNSIGNED) AS battery_mAh
FROM mobileset;


# Subqueries:
# Get the most expensive phone (INR):
SELECT * FROM mobileset
WHERE CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) = (
  SELECT MAX(CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED))
  FROM mobileset
);

# Find the second most expensive mobile (India):
SELECT `modelname`, `launprizeind`
FROM mobileset
WHERE CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) = (
  SELECT MAX(CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED))
  FROM mobileset
  WHERE CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) <
        (SELECT MAX(CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED)) FROM mobileset)
);

# Get the cheapest mobile from each company:
SELECT *
FROM mobileset as m
WHERE CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) = (
  SELECT MIN(CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED))
  FROM mobileset
  WHERE `compname` = m.`compname`
);

# CTE (Common Table Expressions):
# Top 3 expensive mobiles (India) using CTE:
WITH TopMobiles AS (
  SELECT `modelname`, `compname`,
         CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) AS Price_INR
  FROM mobileset
  ORDER BY Price_INR DESC
  LIMIT 3
)
SELECT * FROM TopMobiles;

# List top 5 most expensive mobiles using a CTE:
WITH RankedMobiles AS (
  SELECT `modelname`,
         CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) AS INR_Price
  FROM mobileset
  ORDER BY INR_Price DESC
  LIMIT 5
)
SELECT * FROM RankedMobiles;

#  Get latest model launched by each brand:
WITH MaxYear AS (
  SELECT `compname`, MAX(`launyer`) AS Max_Year
  FROM mobileset
  GROUP BY `compname`
)
SELECT m.*
FROM mobileset m
JOIN MaxYear y ON m.`compname` = y.`compname` AND m.`launyer` = y.Max_Year;


# Window Functions:
# Rank mobiles by INR price:
SELECT `modelname`, `compname`,
       DENSE_RANK() OVER (ORDER BY CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) DESC) AS Price_Rank
FROM mobileset;

# Average price by brand using window function
SELECT `compname`, `modelname`,
       AVG(CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED)) OVER (PARTITION BY `compname`) AS brand_avg_price
FROM mobileset;


# Joins (assume another table):
# Find Mobile Pairs with Different Processors but Same Company:
SELECT A.`modelname` AS Model1, B.`modelname` AS Model2, A.Processor AS Processor1, B.Processor AS Processor2
FROM mobileset A
JOIN mobileset B
  ON A.`compname` = B.`compname`
WHERE A.Processor <> B.Processor
  AND A.`modelname` < B.`modelname`;
  
  # List Flagship vs Mid-Range From Same Brand:
  SELECT A.`modelname` AS Flagship, B.`modelname` AS Midrange, A.`compname`
FROM mobileset A
JOIN mobileset B
  ON A.`compname` = B.`compname`
WHERE CAST(REPLACE(REPLACE(A.`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) > 60000
  AND CAST(REPLACE(REPLACE(B.`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) <= 60000;

# Compare Battery Capacity Models in Same Year:
SELECT A.`modelname` AS Model1, B.`modelname`  AS Model2, A.`compname`
FROM mobileset A
JOIN mobileset B
  ON A.`compname` = B.`compname`
WHERE A.`modelname` < B.`modelname`;

# Find Newer vs Older Models from the Same Brand:
SELECT A.`modelname` AS New_Model, B.`modelname` AS Old_Model,
       A.`compname`, A.`launyer`, B.`launyer`
FROM mobileset A
JOIN mobileset B
  ON A.`compname` = B.`compname`
WHERE A.`launyer` > B.`launyer`;

# TCL = Transaction Control Language:
START TRANSACTION;
UPDATE mobileset
SET RAM = 12
WHERE `modelname` = 'iPhone 16 128GB';
ROLLBACK; -- or COMMIT;

# Our Queries Doesn't run because We are using safe update mode so we run this code:
Set sql_safe_updates=0;

#  Date Logic:
#  Mobiles launched in the last 2 years
SELECT `modelname`, `launyer`
FROM mobileset
WHERE `launyer` >= YEAR(CURDATE()) - 2;

# Get phones with more than 48MP back camera:
SELECT `modelname`, `backcame`
FROM mobileset
WHERE CAST(REPLACE(`backcame`, 'MP', '') AS UNSIGNED) > 48;

#  Show top 5 most expensive mobiles by USD price:
SELECT `modelname`, `launprizeusa`
FROM mobileset
ORDER BY CAST(REPLACE(`launprizeusa`, 'USD ', '') AS UNSIGNED) DESC
LIMIT 5;

# Find all mobiles that have "Pro" in their model name (using like opeartor):
SELECT `modelname`
FROM mobileset
WHERE `modelname` LIKE '%Pro%';

# Find mobiles where processor name starts with 'Snap':
SELECT `modelname`, Processor
FROM mobileset
WHERE Processor LIKE 'Snap%';

# Count how many phones launched per year:
SELECT `launyer`, COUNT(*) AS total_models
FROM mobileset
GROUP BY `launyer`
ORDER BY `launyer` DESC;

#  Calculate price difference between India and USA:
SELECT `modelname`,
       CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) AS Price_INR,
       CAST(REPLACE(REPLACE(`launprizeusa`, 'USD ', ''), ',', '') AS UNSIGNED) AS Price_USD,
       ABS(
         CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS SIGNED) -
         CAST(REPLACE(REPLACE(`launprizeusa`, 'USD ', ''), ',', '') AS SIGNED)
       ) AS Difference
FROM mobileset;

# Show latest phone by each company:
SELECT m.*
FROM mobileset m
JOIN (
  SELECT `compname`, MAX(`launyer`) AS Max_Year
  FROM mobileset
  GROUP BY `compname`
) AS latest
ON m.`compname` = latest.`compname`
AND m.`launyer` = latest.Max_Year;

# Show oldest phone by year:
SELECT * FROM mobileset
WHERE `launyer` = (SELECT MIN(`launyer`) FROM mobileset);


# Views:
# Create a summary view with selected fields: 
CREATE VIEW mobile_summary AS
SELECT `compname`, `modelname`, RAM, `battercapcit`,
       CAST(SUBSTRING_INDEX(`scrensiz`, ' ', 1) AS DECIMAL(3,1)) AS Screen_Inches
FROM mobileset;

# Describe the Structure of a View (like a table):
SHOW COLUMNS FROM mobile_summary;

# Create index on Model Name for faster search:
CREATE INDEX idx_model_name ON mobileset(modelname(100));

# Detect unusual storage formats using REGEXP:
SELECT `modelname`
FROM mobileset
WHERE `modelname` NOT REGEXP '[0-9]+GB$';

# Stored Procedures:
# Procedure to Get Mobiles Above a Given INR Price
DELIMITER $$

CREATE PROCEDURE GetMobilesAbovePrice(IN price_limit INT)
BEGIN
  SELECT `modelname`, `launyer`
  FROM mobileset
  WHERE CAST(REPLACE(REPLACE(`launprizeind`, 'INR ', ''), ',', '') AS UNSIGNED) > price_limit;
END $$

DELIMITER ; 
CALL GetMobilesAbovePrice(80000);

#  Get Mobiles Launched After a Specific Year:
DELIMITER $$

CREATE PROCEDURE GetMobilesAfterYear(IN launch_year INT)
BEGIN
  SELECT `modelname`, `launyer`
  FROM mobileset
  WHERE `launyer` > launyer;
END $$

DELIMITER ;
CALL GetMobilesAfterYear(2022);

# Create Summary Report for One Brand:
DELIMITER $$

CREATE PROCEDURE BrandMobileReport(IN brand_name VARCHAR(100))
BEGIN
  SELECT `modelname`, Processor, RAM, `battercapcit`, `launyer`, `launyer`
  FROM mobileset
  WHERE `compname` = brand_name;
END $$

DELIMITER ;
CALL BrandMobileReport('Samsung');

# Union:
# Combine All Mobiles with Indian & USA Prices – Clean List:
SELECT `modelname`, 'India' AS Country, launprizeind AS Price
FROM mobileset
WHERE launprizeind IS NOT NULL

UNION

SELECT `modelname`, 'USA' AS Country, launprizeusa
FROM mobileset
WHERE launprizeusa IS NOT NULL;

# List Mobiles Launched in 2023 or 2024:
SELECT `modelname`, `launyer`
FROM mobileset
WHERE `launyer` = 2023

UNION

SELECT `modelname`, `launyer`
FROM mobileset
WHERE `launyer` = 2024;

# All Brands Selling in India or USA:
SELECT DISTINCT `compname`
FROM mobileset
WHERE launprizeind IS NOT NULL

UNION

SELECT DISTINCT `compname`
FROM mobileset
WHERE launprizeusa IS NOT NULL;


# Union All:
# Add Source Tag for Data Provenance:
SELECT `modelname`, launprizeind AS Price, 'From India Column' AS Source
FROM mobileset

UNION ALL

SELECT `modelname`, launprizeusa, 'From USA Column'
FROM mobileset;

# Sort the Combined Data:
SELECT `modelname`, 'India' AS Country, launprizeind AS Price
FROM mobileset
WHERE launprizeind IS NOT NULL

UNION ALL

SELECT `modelname`, 'USA', launprizeusa
FROM mobileset
WHERE launprizeusa IS NOT NULL 

ORDER BY `modelname`, Country;

# Trigger:
# Trigger to Auto-Fill Missing Processor Field with ‘Unknown’:

DELIMITER $$

CREATE TRIGGER before_mobile_insert_default_processor
BEFORE INSERT ON mobileset
FOR EACH ROW
BEGIN
  IF NEW.Processor IS NULL OR NEW.Processor = '' THEN
    SET NEW.Processor = 'Unknown';
  END IF;
END $$

DELIMITER ;

# Prevent Duplicate Model Names within the Same Company:
DELIMITER $$

CREATE TRIGGER prevent_duplicate_model
BEFORE INSERT ON mobileset
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM mobiles
    WHERE `modelname` = NEW.`modelname`
      AND `compname` = NEW.`compname`
  ) THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Duplicate model name for the same company not allowed.';
  END IF;
END $$

DELIMITER ;






































