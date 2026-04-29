CREATE TABLE IF NOT EXISTS stores (
	Store_ID INT PRIMARY KEY UNIQUE NOT NULL,
	Store_Name VARCHAR(450) NOT NULL,
	Store_City VARCHAR(450) NOT NULL,
	Store_Location VARCHAR(450) NOT NULL,
	Store_Open_Date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS inventory (
	Store_ID INT UNIQUE NOT NULL,
	Product_ID INT UNIQUE NOT NULL,
	Stock_On_Hand INT UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
	Product_ID INT PRIMARY KEY UNIQUE NOT NULL,
	Product_Name VARCHAR(400) NOT NULL,
	Product_Category VARCHAR(400) NOT NULL,
	Product_Cost REAL NOT NULL,
	Product_Price  REAL NOT NULL
);

CREATE TABLE IF NOT EXISTS sales (
	Sales_ID INT PRIMARY KEY UNIQUE NOT NULL,
	Product_Date DATE NOT NULL,
	Store_ID INT NOT NULL,
	Product_ID INT NOT  NULL,
	Units INT NOT NULL
);

SELECT * FROM stores;
SELECT * FROM inventory;
SELECT * FROM products;
SELECT * FROM sales;



-- Question 1 -- 
-- Which product categories drive the biggest profit ? --
SELECT
		pro.product_category,
	SUM((pro.product_price - pro.product_cost) * sa.units ) AS profit_by_category
FROM	
		products AS pro
JOIN
           sales AS sa
ON 
		pro.product_id = sa.product_id
GROUP BY
	product_category
ORDER BY
		profit_by_category DESC;
-- Toys drive the biggest profit --

-- Is it the same across store locations ? --
SELECT
	st.store_location,
	pro.product_category,
	SUM((pro.product_price - pro.product_cost) * sa.units ) AS profit_by_category
FROM	
		products AS pro
JOIN
           sales AS sa
ON 
		pro.product_id = sa.product_id
JOIN
		stores AS st
ON
		sa.store_id = st.store_id	
GROUP BY
	store_location,
	product_category
ORDER BY
	store_location ASC,
	profit_by_category DESC;
-- For areas around the Airport, Electronics have the highest profit --
-- For areas around Commercial, Electronics have the highest profit --
-- For areas around Downtown, Toys have the highest profit --
-- For areas around Residential, Toys have the highest profit --

-- Question 2 --
-- How much money is tied up in inventory at the toy stores ?  --
SELECT
		inv.store_id,
		SUM(inv. stock_on_hand  *  pro.product_cost) AS tied_up
FROM
	inventory AS inv
LEFT JOIN
	products AS pro
ON
	inv.product_id = pro.product_id
GROUP BY
			inv.store_id
ORDER BY
			inv.store_id;

-- How long will it last ? --
CREATE VIEW total_daily_sales AS (
SELECT
	store_id,
	product_id,
	product_date,
	SUM(units) AS daily_total
FROM
		sales
GROUP BY	
	store_id,
	product_id,
	product_date
ORDER BY
		product_date);
CREATE VIEW avg_daily_sales AS (
SELECT
		store_id,
		product_id,
		ROUND(AVG(daily_total), 0) AS avg_daily_unit_sold
FROM	
		total_daily_sales
GROUP BY
		store_id,
		product_id
ORDER BY
		store_id,
		product_id);

SELECT
		inv.store_id,
		inv.product_id,
		inv.stock_on_hand,
		ads.avg_daily_unit_sold, 
		ROUND(inv.stock_on_hand/ads.avg_daily_unit_sold, 0) AS how_long_it_lasts  
FROM
	inventory AS inv
JOIN
	avg_daily_sales AS ads
ON
	inv.store_id = ads.store_id
AND
	inv.product_id = ads.product_id;

-- Question 3 --
-- Are sales being lost with out-of-stock products at certain locations? --
CREATE VIEW out_of_stock AS (
SELECT
	*
FROM
	inventory
WHERE
	stock_on_hand = 0); 

SELECT
	os.store_id,
	os.product_id,
	 a.avg_daily_unit_sold AS daily_estimated_loss, 
	 os.stock_on_hand
FROM
	out_of_stock AS os
JOIN
	avg_daily_sales AS a
ON
	os.store_id = a.store_id
AND
	os.product_id = a.product_id;