-- Joins
Problem 1: To findout IDs of Facebook pages that have received zero likes.

select P.page_id
from Pages P left join Page_likes L on
P. page_id = L. page_id
group by P.page_id
Having count(L.liked_date) = 0
order by P.page_id;

Problem 2: To find the total number of times products were purchased for each category, including categories with no orders.

select C. CategoryName as categoryname, 
count(O.OrderID) as TotalOrders
from Categories C join Products P on
C. CategoryID = P. CategoryID
join Order_Details D on
P. ProductID = D. ProductID
join Orders O on 
D. OrderID = O.OrderID
group by C. CategoryID;


Problem 3:  To find the top 5 customers by their total purchase amount (rounded to 2 decimal places), considering the price and quantity of each product they ordered. 
Select C.customerName as CustomerName,  
round(sum(P. Price*D. Quantity),2) as  TotalPurchaseAmount
from Customers C join Orders O on 
C. customerId = O. CustomerID
join Order_Details D on
D. OrderID = O. OrderID 
join Products P on 
P. ProductID = D. ProductID
group by C.customerName
order by sum(P. Price*D. Quantity) desc limit 5;

Finding top 5 users
Problem 4: Identify the top 5 most active users who have spent more than 10,000 seconds on at least one session. 
'Most active' is defined as having the highest number of sessions. 
select user_id
from sessions_data
where user_id in (select distinct user_id
from sessions_data
where secs_elapsed > 10000)
group by user_id
order by count(*) desc limit 5;

Finding Average
Problem 5: Determine the average age of users by destination country, considering only those with a booking and available age data. 
Sort the results from the youngest to the oldest users.
select country_destination, avg(age) as average_age
from users
where date_first_booking is not null and country_destination != 'NDF' and age is not null
group by country_destination
order by avg(age) asc;

Analyzing user sessions impact bookings.
Problem 6: Write a query to find users with fewer than 5 sessions who made a booking to the destination "US".
select U. id, count(*) as session_count
from users U join sessions_data S
on U. id = S. user_id
where U. country_destination = 'US'
group by U. id
having count(*) < 5
order by count(*) desc;

Problem 7: Identify the top 5 most common actions performed by users who made a booking (i.e., country_destination is not 'NDF') and the devices they use for these actions.
select S. action,
S. device_type,
count(*) as action_count
from users U join sessions_data S 
on U. id = S. user_id
where U. country_destination != 'NDF'
group by S. action, S. device_type
Order by count(*) desc limit 5;

CASE statement
Problem 8: Create a report using SQL that summarizes the total order value for each customer order and categorizes it into "Low", "Medium", or "High" based on predefined order value ranges.
select O. OrderID, C. customerName as CustomerName, 
round(Sum(P.Price*D.Quantity),2) as OrderTotal,
CASE 
when Sum(P.Price*D.Quantity) >= 5000 then 'High'
when Sum(P.Price*D.Quantity) between 1000 and 
5000 then 'Medium'
Else 'Low' END
as OrderCategory
from Customers C join Orders O on
C. customerid = O. CustomerID
join Order_Details D on 
O. OrderID = D.OrderID 
join products P on
D. ProductID = P. ProductID
group by O.OrderID;

Subqueries
Problem 9: Write a query to find the most frequently ordered product and categorize its popularity as 'Popular' if it has received more than 50 orders, otherwise categorize it as 'Average'.
select P.ProductName as productname, 
count(D.OrderID) as totalorders, 
CASE 
when count(D.OrderID) > 50 then "Popular"
else "Average"
END 
as popularity
from Order_Details D left join Products P
on D.ProductID = P.ProductID
where D.ProductID = (select P1.ProductID
from Order_Details D1 left join Products P1
on D1.ProductID = P1.ProductID
group by D1.ProductID
order by count(D.OrderID) desc limit 1)
group by P.ProductID, P.ProductName;

Date Manipulation
Problem 10: Write a SQL query to find the total revenue for each product category, but only include orders placed on or after May 28, 1996, minus an interval of 4 months. Include only categories where the total revenue exceeds 10,000.
select C.CategoryName as categoryname, 
round(sum(P.Price * D.Quantity),2) as total_revenue
from Categories C join Products P on 
C.CategoryID = P.CategoryID
join Order_Details D on
P.ProductID = D.ProductID
join Orders O on
D.OrderID = O.OrderID
where O.OrderDate >= DATE_SUB('1996-05-28', INTERVAL 4 MONTH)
group by C.CategoryName
having round(sum(P.Price * D.Quantity),2) > 10000;

Window functions -  LAG
Problem 11: Write a SQL query to calculate the total sales for each product by month. In addition to this, you will calculate the previous month's sales and the month-over-month growth rate for each product.
select ProductID, ProductName, month, total_sales, previous_month_sales,
round((total_sales-previous_month_sales)/(previous_month_sales)*100,2) as growth_rate
from (select ProductID, ProductName, month, total_sales,
lag(total_sales) over(partition by ProductID order by month) as previous_month_sales
from (select P.ProductID, P.ProductName,
Date_format(O.OrderDate, '%Y-%m') as month,
round(sum(P.Price*D.Quantity),2) as total_sales
from Products P join Order_Details D on
P.ProductID = D.ProductID join Orders O on
D. OrderID = O. OrderID
group by P.ProductID, P.ProductName, Date_format(O.OrderDate, '%Y-%m')) as Sales) as monthly_sales;

Window functions -  LEAD
Problem 12: Write an SQL query to calculate the total sales amount for each year and compare it to the total sales amount for the following year.
select year, total_sales_amount, 
lead(total_sales_amount) over(order by year) as next_year_total_sales_amount
from (select year(purchase_date) as year, 
round(sum(Pr.product_price*P.quantity_purchased),2) as total_sales_amount
from Purchases P join Products Pr on
P.product_id = Pr.product_id
group by year(purchase_date)) as yearly_sales;

Window functions - Rolling Average
Problem 13: Write an SQL query to calculate the total commission for each employee for each quarter and the rolling average commission for the past three quarters. 
select year_and_quarter, total_commission,
round(avg(total_commission) over(order by year_and_quarter 
rows between 2 preceding and current row),2)
as rolling_avg_commission
from (select concat(year(sale_date), "-",
case 
when month(sale_date) between 1 and 3 then 'Q1'
when month(sale_date) between 4 and 6 then 'Q2'
when month(sale_date) between 7 and 9 then 'Q3'
else 'Q4'
end) as year_and_quarter,
sum(E.quantity_sold * P.commission_rate) as total_commission
from employee_sales E join Products P on
E. product_id = P. product_id
group by E.employee_id, year_and_quarter) as commission;

Window functions - Row number
Problem 14: Assign a sequential number to each order for every customer, starting from the earliest order date. 
select CustomerID, OrderID, OrderDate, OrderNum,
case
when OrderNum = 1 then 'First Order'
else 'Subsequent Order'
end as OrderCategory
from(select CustomerID, OrderID, OrderDate, 
row_number()over(partition by CustomerID order by OrderDate asc) as OrderNum
from Orders) as temp;

Window functions - Rank
Problem 15: Write a SQL query to rank the shippers based on the total number of orders they have shipped.
select ShipperID, 
count(OrderID) as TotalOrders,
rank() over(order by count(OrderID) desc) as ShipperRank
from Orders
group by ShipperID;

Window functions - Running total
Problem 16: Write a query to calculate the running total of sales for each product category, but only include sales amounts that are 500 or more in the running total.
select product_category, 
case when sale_amount >=500 then sale_amount else 0
end as sale_amount,
sum(case
when sale_amount >= 500 then sale_amount
else 0 end) over(partition by product_category order by sale_amount desc) as running_total
from sales_data
order by product_category, sale_amount desc;


