Create database Supply_chainDB


select *
from supply_chain_data


--Changing Column names
EXEC sp_rename 'Supply_chain_data.Customer_demographics', 'Customer_Gender', 'COLUMN'
EXEC sp_rename 'Supply_chain_data.Availability', 'Availabile_for_sale', 'COLUMN'
EXEC sp_rename 'Supply_chain_data.Lead_times', 'Customer_Lead_time', 'COLUMN'
EXEC sp_rename 'Supply_chain_data.Lead_time', 'Supplier_Lead_time', 'COLUMN'
EXEC sp_rename 'Supply_chain_data.Costs', 'Total_Cost', 'COLUMN'



/* Change Float column to DECIMAL(…,2)*/
alter table Supply_chain_data
alter column price decimal(10,2)

alter table Supply_chain_data
alter column Shipping_costs decimal(10,2)

alter table Supply_chain_data
alter column Manufacturing_costs decimal(10,2)

alter table Supply_chain_data
alter column Defect_rates decimal(10,1)

alter table Supply_chain_data
alter column Total_cost decimal(10,2)

alter table Supply_chain_data
alter column  Revenue_generated decimal(10,2)


/* add Constraint to Check all money_-related columns*/

alter table Supply_chain_data
add constraint check_price Check ( Price >= 0)

alter table Supply_chain_data
add constraint checks_Shipping_cost check (Shipping_costs >=0)

alter table Supply_chain_data
add constraint checks_Manufacturing_Costs check (Manufacturing_Costs >=0 ) 

alter table Supply_chain_data
add constraint checks_Total_cost check (Total_Cost >=0) 
 



/* Calculated  Supply Cost */
alter table Supply_chain_data
add Supplier_cost as (Total_Cost -(Manufacturing_costs + Shipping_costs) )


/* Calculated Profit */
alter table Supply_chain_data
add Profit as ( Revenue_generated - Total_Cost)


select *
from Supply_chain_data


/* Calculated Defective Units */
alter table Supply_chain_data
add Defective_units int

UPDATE Supply_chain_data
SET Defective_units = Production_Volumes *(Defect_rates / 100);


/* Calculated Defecrive Units */
alter table Supply_chain_data
add Accepted_units int

UPDATE Supply_chain_data
SET Accepted_units = Production_Volumes -  CAST( Production_Volumes *(Defect_rates / 100) As int);




/* Check columns are not null */
Select *
from Supply_chain_data
where Product_type is null

Select *
from Supply_chain_data
where SKU is null

Select *
from Supply_chain_data
where Price is null

Select *
from Supply_chain_data
where Availabile_for_sale is null

Select *
from Supply_chain_data
where Number_of_Products_sold is null

Select *
from Supply_chain_data
where Customer_Gender is null

Select *
from Supply_chain_data
where stock_levels is null

Select *
from Supply_chain_data
where Customer_Lead_time is null

Select *
from Supply_chain_data
where Order_quantities is null

Select *
from Supply_chain_data
where Shipping_times is null

Select *
from Supply_chain_data
where Shipping_carriers is null

Select *
from Supply_chain_data
where Shipping_Costs is null

Select *
from Supply_chain_data
where supplier_Name is null

Select *
from Supply_chain_data
where Location is null

Select *
from Supply_chain_data
where Supplier_Lead_time is null

Select *
from Supply_chain_data
where Production_Volumes is null

Select *
from Supply_chain_data
where Manufacturing_lead_time is null

Select *
from Supply_chain_data
where Manufacturing_costs is null

Select *
from Supply_chain_data
where Inspection_results is null

Select *
from Supply_chain_data
where Defect_rates is null

Select *
from Supply_chain_data
where Transportation_modes is null

Select *
from Supply_chain_data
where Routes is null

Select *
from Supply_chain_data
where Total_Cost is null;



/*Find duplicate records*/
WITH DuplicateCheck AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY SKU, Product_type, Price ,Number_of_Products_sold,
                         Customer_Gender, Availabile_for_sale,stock_levels,Customer_Lead_time,Order_quantities,
                         Shipping_times,Shipping_carriers,supplier_Name,Location,Supplier_Lead_time,Production_Volumes,
                         Manufacturing_lead_time,Inspection_results,Defect_rates,Transportation_modes,Routes,Total_Cost

            ORDER BY SKU
        ) AS rn
    FROM Supply_chain_data
)
SELECT *
FROM DuplicateCheck
WHERE rn > 1;



/*Find MIN , MAX*/
SELECT 
    MIN(Price) AS MinPrice,
    MAX(Price) AS MaxPrice,
    MIN(Shipping_Costs) AS MinShippingCost,
    MAX(Shipping_Costs) AS MaxShippingCost,
    MIN(Manufacturing_costs) AS MinManufacturingCost,
    MAX(Manufacturing_costs) AS MaxManufacturingCost,
    MIN(stock_levels) AS MinStock,
    MAX(stock_levels) AS MaxStock,
    MIN(Defect_rates) AS MinDefectRate,
    MAX(Defect_rates) AS MaxDefectRate
FROM Supply_chain_data;


SELECT Shipping_Carriers, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY Shipping_Carriers

SELECT Location, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY Location
ORDER BY CountRows DESC;

SELECT Product_Type, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY Product_Type
ORDER BY CountRows DESC;

SELECT supplier_Name, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY supplier_Name
ORDER BY CountRows DESC;

SELECT Location, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY Location
ORDER BY CountRows DESC;

SELECT Routes, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY Routes
ORDER BY CountRows DESC;

SELECT Customer_Gender, COUNT(*) AS CountRows
FROM Supply_chain_data
GROUP BY Customer_Gender
ORDER BY CountRows DESC;



select *
from Supply_chain_data

--Top 5 Most Profitable Products (SKUs)
select top 5 Sku  ,	round(Profit , 2) as profit
from  Supply_chain_data
order by Profit desc

--Top Performing Product Categories

select Product_Type , sum(Order_Quantities) as[ total orders]
from  Supply_chain_data
group by Product_Type
order by Product_Type desc



-- Revenue Performance by Product Type

select Product_Type , round(sum(Revenue_generated) , 2) as [Total revenue]
from  Supply_chain_data
group by Product_Type
order by Product_Type desc




-- Average Supplier Lead Time
select Supplier_Name , AVG(Supplier_Lead_Time) as [average time by each supplier]
from  Supply_chain_data
group by Supplier_Name









--Defect Rate vs Supplier Lead Time per Supplier
select supplier_Name , round(avg(Defect_Rates) , 2) as [total defect rates by each supplier] , Cast(Avg(Supplier_Lead_time) as float) as AVG_SupLead  
from  Supply_chain_data
group by Supplier_Name 
order by sum(Supplier_Lead_Time) asc










select distinct Supplier_Name
from Supply_chain_data



/*
--the number suppliers in each city

select  Location , count(Supplier_Name) as [total number of suppliers in each city] 
from Supply_chain_data
group by Location
*/












--Average Shipping Time by Carrier

select Shipping_Carriers , avg(Shipping_Times * 1.0) as [average shipping time by each carrier]
from Supply_chain_data
group by Shipping_Carriers














-- Comparison of Shipping Costs Across Transport Modes

select Transportation_Modes , avg(Shipping_Costs) as [average cost / transportation mode]
from Supply_chain_data
group by Transportation_Modes










--Route Efficiency (Time / Cost)



select Routes , avg((Shipping_Times)/(Shipping_Costs)) as [route effeciency]
from Supply_chain_data
group by routes





--Carrier Performance (Time vs Cost):
select Shipping_carriers , cast(avg(Shipping_times) as decimal(10,2)) as AVG_Shiptime,
                           Cast (avg(Shipping_costs)as decimal(10,2) )as AVG_Shipcost
from Supply_chain_data
group by Shipping_carriers






--Manufactor

-- manufactur lead time cost production volume


SELECT 
    CASE 
        WHEN Manufacturing_Lead_Time BETWEEN 1 AND 5 THEN '1-5'
        WHEN Manufacturing_Lead_Time BETWEEN 6 AND 10 THEN '6-10'
        WHEN Manufacturing_Lead_Time BETWEEN 11 AND 15 THEN '11-15'
        WHEN Manufacturing_Lead_Time BETWEEN 16 AND 20 THEN '16-20'
        WHEN Manufacturing_Lead_Time BETWEEN 21 AND 25 THEN '21-25'
        WHEN Manufacturing_Lead_Time BETWEEN 26 AND 30 THEN '26-30'
        ELSE 'Above 30'
    END AS LeadTime_Range,
    AVG(Manufacturing_Costs) AS Avg_Manufacturing_Cost,
	avg(Production_Volumes)  as avg_production_vol
FROM 
    Supply_chain_data
GROUP BY 
    CASE 
        WHEN Manufacturing_Lead_Time BETWEEN 1 AND 5 THEN '1-5'
        WHEN Manufacturing_Lead_Time BETWEEN 6 AND 10 THEN '6-10'
        WHEN Manufacturing_Lead_Time BETWEEN 11 AND 15 THEN '11-15'
        WHEN Manufacturing_Lead_Time BETWEEN 16 AND 20 THEN '16-20'
        WHEN Manufacturing_Lead_Time BETWEEN 21 AND 25 THEN '21-25'
        WHEN Manufacturing_Lead_Time BETWEEN 26 AND 30 THEN '26-30'
        ELSE 'Above 30'
    END



--Defect Rate vs Production Volume

   SELECT
    CASE 
        WHEN Production_Volumes BETWEEN 100 AND 250 THEN '100–250'
        WHEN Production_Volumes BETWEEN 251 AND 500 THEN '251–500'
        WHEN Production_Volumes BETWEEN 501 AND 750 THEN '501–750'
        WHEN Production_Volumes BETWEEN 751 AND 1000 THEN '751–1000'
        ELSE 'Above 1000'
    END AS Production_Volume_Group,
    
    ROUND(AVG(Defect_Rates), 2) AS Avg_Defect_Rate

FROM Supply_chain_data
GROUP BY 
    CASE 
        WHEN Production_Volumes BETWEEN 100 AND 250 THEN '100–250'
        WHEN Production_Volumes BETWEEN 251 AND 500 THEN '251–500'
        WHEN Production_Volumes BETWEEN 501 AND 750 THEN '501–750'
        WHEN Production_Volumes BETWEEN 751 AND 1000 THEN '751–1000'
        ELSE 'Above 1000'
    END
ORDER BY 
    MIN(Production_Volumes);




/*
--how much time does each product take to be made



select Product_Type , sum(Manufacturing_Lead_Time) as [total production time]
from Supply_chain_data
group by Product_Type
order by sum(Manufacturing_Lead_Time) desc
*/



/*
--Stockout Risk Index

SELECT  
    Product_Type, 
    AVG(Stock_Levels/Order_Quantities) AS [Total Stock Out Risk for Each Product]
FROM 
    Supply_chain_data
GROUP BY 
    Product_Type





-- warehousing cost of each product type

select Product_Type , round(sum( Warehousing_cost),2) as [warehousing cost for each type]
from Supply_chain_data
group by Product_Type
*/




--Sales by Customer Gender

SELECT 
    Customer_Gender,
    ROUND(SUM(Revenue_generated), 2) AS [Sales per Gender],
    ROUND(
        (SUM(Revenue_generated) * 100.0 / SUM(SUM(Revenue_generated)) OVER ()),
        2
    ) AS [Percentage of Total (%)]
FROM Supply_chain_data
GROUP BY Customer_Gender
ORDER BY [Sales per Gender] DESC;



select *
from Supply_chain_data








/*
-- time to reach each city 


select Location , avg(Customer_Lead_Time) as [average time to reach each city]
from Supply_chain_data
group by Location
order by avg(Customer_Lead_Time) asc

*/




--Manufacturing Lead Time / Production Volume

select top 15 Sku , sum(Manufacturing_Lead_Time *1.0)/sum(Production_Volumes*1.0) as [production effeciency]		
from Supply_chain_data
group by Sku





--Cross-Functional Analysis

--cost break down 


select Product_Type,sum(Supplier_cost) as [Supplier cost], sum(Manufacturing_Costs) AS [manufacturing cost] , sum(Shipping_Costs) as [shipping cost] 
from Supply_chain_data
group by Product_Type

Select *
from supply_chain_data






--time break down


SELECT 
    

    -- Percentage contribution of Customer Lead Time
    ( 
        (SUM(Supplier_Lead_Time) * 100.0) /
        (SUM(Customer_Lead_Time) + SUM(Manufacturing_Lead_Time) + SUM(Shipping_Times))
    ) AS [supplier Lead Time %],

    -- Percentage contribution of Manufacturing Lead Time
    ( 
        (SUM(Manufacturing_Lead_Time) * 100.0) /
        (SUM(Customer_Lead_Time) + SUM(Manufacturing_Lead_Time) + SUM(Shipping_Times))
    ) AS [Manufacturing Lead Time %],

    -- Percentage contribution of Shipping Time
    ( 
        (SUM(Shipping_Times) * 100.0) /
        (SUM(Customer_Lead_Time) + SUM(Manufacturing_Lead_Time) + SUM(Shipping_Times))
    ) AS [Shipping Time %]

FROM supply_chain_data








