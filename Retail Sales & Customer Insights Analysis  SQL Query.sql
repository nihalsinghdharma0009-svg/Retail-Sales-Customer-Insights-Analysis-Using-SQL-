-- 1. List all customers.
   select * from Customer1

-- 2. List the first name, last name, and city of all customers.
   select distinct FirstName,LastName,City from Customer1;
    
-- 3. List the customers in Sweden. Remember it is "Sweden" and NOT "sweden" because 
-- filtering value is case sensitive in Redshift.
   select distinct * from Customer1
   where Country = 'Sweden'

-- 4. Create a copy of Supplier table. Update the city to Sydney for supplier starting 
-- with letter P.

			-- INTO: to create copy of a table
			/*-- SYNTAX: SELECT * INTO <new_tb>
			             FROM TB_NAME  */

   select * into supplier1_copy
   from Supplier1 

   UPDATE supplier1_copy SET City= 'Sydney'
   WHERE CompanyName LIKE 'p%'
   select * from supplier1_copy
   where CompanyName like 'p%'

   select * from Supplier1
   where City ='sydney'

-- 5. Create a copy of Products table and Delete all products with unit price higher 
-- than $50.
   SELECT * INTO Product1_copy 
   FROM Product1
   DELETE FROM product1_copy
   WHERE UnitPrice > 50

-- 6. List the number of customers in each country.
   select distinct Country,COUNT(customer1_id) as cust_count from Customer1
   group by Country

-- 7.List the number of customers in each country sorted high to low.
   select distinct country, count(customer1_id) cust_count from Customer1
   group by Country
   order by cust_count desc

-- 8. List the total amount for items ordered by each customer
	select distinct customer1_id,CONCAT(FirstName,' ',LastName) as cust_name,
    SUM(TotalAmount) as Total_amt
    from Customer1 as c
    inner join Order1 as o
    on c.customer1_id=o.CustomerId
    group by customer1_id,CONCAT(FirstName,' ',LastName)

--9. List the number of customers in each country. Only include countries with more than 
-- 10 customers.
  
   select Country,COUNT(customer1_id) cust_count from Customer1
   group by Country
   having COUNT(customer1_id) > 10

--10. List the number of customers in each country, except the USA, sorted high to low. 
-- Only include countries with 9 or more customers
   
   select Country,COUNT(customer1_id) as cust_count from Customer1
   where Country not in ('usa') 
   group by Country
   having COUNT(customer1_id) > 9
   order by cust_count desc

-- 11.List all customers whose first name or last name contains "ill".

   select * from Customer1
   where CONCAT(FirstName,' ',LastName) like '%ill%'

-- 12. List all customers whose average of their total order amount is between $1000 and
-- $1200. Limit your output to 5 results.

   select top 5 customer1_id,CONCAT(FirstName,' ',LastName) cust_name,avg(TotalAmount) order_amt
   from Customer1 as c
   inner join Order1 as o
   on c.customer1_id=o.CustomerId
   group by customer1_id,CONCAT(FirstName,' ',LastName)
   having avg(TotalAmount) between 1000 and 1200

-- 13. List all suppliers in the 'USA', 'Japan', and 'Germany', ordered by country from
-- A-Z, and then by company name in reverse order.
   
   select * from Supplier1   
   where Country in ('usa','japan','germany')   
   order by Country,CompanyName desc

-- 14. Show all orders, sorted by total amount (the largest amount first), within each 
-- year.

   select order1_id,OrderDate,DATEPART(YEAR,OrderDate) as years,TotalAmount from Order1
   order by years ,TotalAmount desc

-- 15. Products with UnitPrice greater than 50 are not selling despite promotions. You are
-- asked to discontinue products over $25. Write a query to relfelct this. Do this in the 
-- copy of the Product table. DO NOT perform the update operation in the Product table.

   select * into products_copy
   from Product1
   delete from products_copy
   where UnitPrice >50
   select * from Product1
   where UnitPrice >50

-- 16. List top 10 most expensive products.
   select top 10 * from Product1
   order by UnitPrice desc

-- 17. Get all but the 10 most expensive products sorted by price.

/*------------------------------------- offset-----------------------------
-- OFFSET can only be used if order by exists in the code.
-- OFFSET works in the similar manner of that of excel

*/
   select * from Product1
   order by UnitPrice desc
   offset 10 rows
   
-- 18. Get the 10th to 15th most expensive products sorted by price

----------------------------FETCH--------------------------------------
-- FETCH can be used only if OFFSET is used
-- syntax: FETCH next|prior|last|first 'n' rows only
   select * from Product1
   order by UnitPrice desc
   offset 9 rows
   fetch next 5 rows only

-- 19. Write a query to get the number of supplier countries. Do not count duplicate 
-- values.

   select COUNT(distinct Country) as supplier_countries 
   from Supplier1

-- 20. Find the total sales cost in each month of the year 2013.

   select MONTH(OrderDate) as months,FORMAT(OrderDate,'MMMM') months_name,SUM(TotalAmount) as Total_sales
   from Order1
   where YEAR(OrderDate)=2013
   group by MONTH(OrderDate),FORMAT(OrderDate,'MMMM')
   order by months
   
--21. List all products with names that start with 'Ca'.
  
  select * from Product1
  where ProductName like 'ca%'

-- 22. List all products that start with 'Cha' or 'Chan' and have one more character.
   
  SELECT *
  FROM Product1
  WHERE ProductName LIKE 'CHA_'
			OR 
  ProductName LIKE 'CHAN_'

--23. Your manager notices there are some suppliers without fax numbers. He seeks your 
-- help to get a list of suppliers with remark as "No fax number" for suppliers who do 
-- not have fax numbers (fax numbers might be null or blank).Also, Fax number should be 
-- displayed for customer with fax numbers.

   select supp_id,CompanyName,ContactName,City,Country,Phone,
   case
        when Fax Is null or Fax = ''
        then 'NO fax number'
        else Fax
   end as Fax
   from Supplier1
------OR
   
   select supp_id,CompanyName,ContactName,City,Country,Phone,
   coalesce(fax,'No fax number') as labels from Supplier1

-- 24. List all orders, their orderDates with product names, quantities, and prices.
   
   select order1_id,OrderDate,product1_id,ProductName,SUM(order1_id) as Quantities,SUM(p.UnitPrice) as Price 
   from Order1 as o
   inner join OrderItem1 as oi
   on o.order1_id=oi.OrderId
   inner join Product1 as p
   on oi.ProductId=p.product1_id
   group by order1_id,OrderDate,ProductName,product1_id

-- 25. List all customers who have not placed any Orders.
   
   select c.* from Customer1 as c
   left join Order1 as o
   on c.customer1_id=o.CustomerId
   where order1_id is null 

-- 26. List suppliers that have no customers in their country, and customers that have no 
-- suppliers in their country, and customers and suppliers that are from the same country

   select FirstName,LastName,c.Country as customer_country,s.Country as supplier_country,CompanyName 
   from Supplier1 as s
   left join Customer1 as c
   on s.Country=c.Country
   where customer1_id is null 
   union all
   select FirstName,LastName,c.Country as customer_country,s.Country as supplier_country,CompanyName 
   from Supplier1 as s
   right join Customer1 as c
   on s.Country=c.Country
   where supp_id is null 
   union all
   select FirstName,LastName,c.Country as customer_country,s.Country as supplier_country,CompanyName 
   from Supplier1 as s
   inner join Customer1 as c
   on s.Country=c.Country

-- 27. Match customers that are from the same city and country. That is you are asked to 
-- give a list of customers that are from same country and city. Display firstname, 
-- lastname, city and coutntry of such customers.

   SELECT A.FirstName AS FirstName1, A.LastName as LastName1,
   b.FirstName as FirstName2, b.LastName as LastName2, a.City as City, a.Country as Country
   FROM Customer1 AS A
   INNER JOIN Customer1 AS B
   ON A.City = B.City
   		AND
   A.Country = B.Country
   where a.FirstName <> b.FirstName
   order by country

-- 28. List all Suppliers and Customers. Give a Label in a separate column as 'Suppliers' 
-- if he is a supplier and 'Customer' if he is a customer accordingly. Also, do not 
-- display firstname and lastname as two fields; Display Full name of customer or supplier.
   select case
          when ContactName in ( select CONCAT(FirstName,' ',LastName) from Customer1)
   	        then 'Customer'
   	        else 'Supplier'
          end as Type
   ,* from
   (select CONCAT(FirstName,' ',LastName) as ContactName,
   City,Country,Phone
   from Customer1 
   union all
   select ContactName,City,Country,Phone from Supplier1
   ) as x

--29. Create a copy of orders table. In this copy table, now add a column city of type 
-- varchar (40). Update this city column using the city info in customers table.

-- Step 1: Create a copy of Orders table
   select * into order1_copy from Order1

-- Step 2: Add city column to the copy table
   ALTER TABLE Order1_Copy 
   ADD city VARCHAR(40);

-- Step 3: Update city column using JOIN with Customers table
   UPDATE order1_copy 
   SET city = c.city
   FROM order1_copy oc
   INNER JOIN Customer1  as c ON oc.customerid = c.customer1_id;

----OR Second approach by JOIN
    select o.*, c.City into Order2copy
    from Order1 as o
    inner join Customer1 as c
    on o.CustomerId = c.customer1_id

-- 30. Suppose you would like to see the last OrderID and the OrderDate for this last 
-- order that was shipped to 'Paris'. Along with that information, say you would also 
-- like to see the OrderDate for the last order shipped regardless of the Shipping City. 
-- In addition to this, you would also like to calculate the difference in days between 
-- these two OrderDates that you get. Write a single query which performs this.
   
   select *,DATEDIFF(DAY,LastParisOrder,LastOrderDate) as DifferenceinDays 
   from 
   (select top 1 order1_id as ID,OrderDate as LastParisOrder,
       (select MAX(OrderDate) from Order1) as LastOrderDate
        from Order1 as o
        inner join Customer1 as c
        on o.CustomerId=c.customer1_id
        where City = 'paris'
        order by OrderDate desc
   ) as x
   
-- 31. Find those customer countries who do not have suppliers. This might help you 
-- provide better delivery time to customers by adding suppliers to these countires. 
-- Use SubQueries.

-- 1st way: using joins
   select c.* from Customer1 as c
   left join Supplier1 as s
   on c.Country =s.Country
   where s.supp_id is null

-- 2nd way: using subquery
  select * from Customer1 
  where Country not in (select Country from Supplier1)

-- 32. Suppose a company would like to do some targeted marketing where it would contact
-- customers in the country with the fewest number of orders. It is hoped that this 
-- targeted marketing will increase the overall sales in the targeted country. You are 
-- asked to write a query to get all details of such customers from top 5 countries with 
-- fewest numbers of orders. Use Subqueries.

   select c.*, count(o.order1_id) as order_count
   from Customer1 as c
   inner join Order1 as o
   on c.customer1_id = o.CustomerId
   where Country in (	select top 5 Country --, count(o.Id) as Order_Count
   					from Order1 as o
   					inner join Customer1 as c
   					on o.CustomerId = c.customer1_id
   					group by Country
   					order by count(o.order1_id) asc
   				    )
   group by c.customer1_id, FirstName, LastName, City, Country, Phone
   order by Country

-- 33. Let's say you want report of all distinct "OrderIDs" where the customer did not 
-- purchase more than 10% of the average quantity sold for a given product. This way you 
-- could review these orders, and possibly contact the customers, to help determine if 
-- there was a reason for the low quantity order. Write a query to report such orderIDs.

   select distinct OrderId 
   from OrderItem1 as oi
   inner join  (select productid, avg(quantity) as avg_qty 
   				from OrderItem1
   				group by productid
   			    ) as x
   on oi.ProductId = x.ProductId
   where Quantity < avg_qty * 0.1

-- 34. Find Customers whose total orderitem amount is greater than 7500$ for the year
-- 2013. The total order item amount for 1 order for a customer is calculated using the 
-- formula UnitPrice * Quantity * (1 - Discount). DO NOT consider the total amount column 
-- from 'Order' table to calculate the total orderItem for a customer.

   select c.customer1_id, concat(FirstName, ' ', LastName) as Cust_Name, 
   SUM(unitprice * Quantity * (1-Discount) ) as [Order Amount]
   from Customer1 as c
   inner join Order1 as o
   on c.customer1_id = o.CustomerId
   inner join OrderItem1 as oi
   on oi.OrderId = o.order1_id
   where year(orderdate) = 2013
   group by c.customer1_id, concat(FirstName, ' ', LastName)
   having SUM(unitprice * Quantity * (1-Discount) ) > 7500
  
-- 35. Display the top two customers, based on the total dollar amount associated with 
-- their orders, per country. The dollar amount is calculated as OI.unitprice * 
-- OI.Quantity * (1 - OI.Discount). You might want to perform a query like this so you 
-- can reward these customers, since they buy the most per country.
   
   select customer1_id, FirstName, LastName, Country
   from (
   		   select c.customer1_id, FirstName, LastName, Country, 
   		   SUM(unitprice * Quantity * (1-Discount) ) as [Order Amount],
   		   DENSE_RANK() over(partition by country 
   		   				  order by SUM(unitprice * Quantity * (1-Discount) ) DESC) AS RANKS
   		   from Customer1 as c
   		   inner join Order1 as o
   		   on c.customer1_id = o.CustomerId
   		   inner join OrderItem1 as oi
   		   on oi.OrderId = o.order1_id
   		   group by c.customer1_id, FirstName, LastName, Country
   ) as x
   where RANKS <= 2

   -- 36. Create a View of Products whose unit price is above average Price.
create view Prod_above_avg
as
	select product1_id, ProductName, sum(UnitPrice) as Unit_Price
	from Product1
	group by product1_id, ProductName
	having sum(UnitPrice)  > (select avg(UnitPrice) from Product1)
select * from Prod_above_avg
-- 37. Write a store procedure that performs the following action:

/*1. Check if Product_copy table (this is a copy of Product table) is present. 
  2. If table exists, the procedure should drop this table first and recreated.
  3. Add a column Supplier_name in this copy table. Update this column with that of
'CompanyName' column from Supplier tab */

-- sp_rename 'tb.old_col', 'new_col'

CREATE PROCEDURE SP37 
AS
	 if 'ProductCopy' IN (select TABLE_NAME from INFORMATION_SCHEMA.TABLES)
	 begin
			DROP TABLE ProductCopy
			SELECT P.*, S.CompanyName AS Supplier_Name into Product_Copy
			FROM Product1 AS P
			INNER JOIN Supplier1 AS S
			ON P.SupplierId = S.supp_id
	end

exec SP37

CREATE PROCEDURE SP1 @tb varchar(30)
AS
	 if @tb IN (select TABLE_NAME from INFORMATION_SCHEMA.TABLES)
	 begin
			DECLARE @SQLStatement VARCHAR(MAX);
            SET @SQLStatement = 'DROP TABLE ' + QUOTENAME(@Tb);

			 -- Execute the dynamic SQL statement
			 EXEC(@SQLStatement);

			 SELECT P.*, S.CompanyName AS Supplier_Name into Product_Copy100
			FROM Product1 AS P
			INNER JOIN Supplier1 AS S
			ON P.SupplierId = S.supp_id
	end
	
exec SP1 @tb = 'Product_Copy10'
select * from Product_Copy10