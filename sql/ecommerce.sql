
--CREATE DATABASE ecommerce_project;

--use ecommerce_project

--select * from [dbo].[ecommerce_sales_cleaned]

--EXEC sp_rename 'dbo.orders', 'orders_backup';

--select * from [dbo].[ecommerce_sales_cleaned_new]

--select * into orders from [dbo].[ecommerce_sales_cleaned_new]

--select * from orders

--select * from INFORMATION_SCHEMA.columns where TABLE_NAME like 'orders'

--alter table orders alter column total_amount decimal(18,2)
--alter table orders alter column shipping_cost decimal(18,2)
--alter table orders alter column profit_margin decimal(18,2)
--alter table orders alter column price decimal(18,2)
--alter table orders alter column product_id int

--select top 3 * from orders

-- 	Monthly Sales Performance
SELECT
    order_year,
    order_month,
    SUM(total_amount) AS monthly_revenue,
    COUNT(order_id) AS number_of_orders,
    COUNT(DISTINCT customer_id) AS number_of_unique_customers
FROM orders
GROUP BY order_year,order_month
ORDER BY order_year,order_month;


-- Average Order Value (AOV) by year and month
SELECT
    order_year,
    order_month,
    AVG(total_amount) AS AOV
FROM orders
GROUP BY order_year, order_month
ORDER BY order_year DESC, order_month DESC;


 -- Monthly category performance
SELECT
    order_year,
    order_month,
    category,
    SUM(total_amount) AS [total revenue],
    SUM(quantity) AS [total quantity sold]
FROM orders
GROUP BY order_year, order_month, category
ORDER BY order_year, order_month, [total revenue] DESC


-- Top 10 products by revenue 
select top 10
    product_id,
    sum(total_amount)[revenue]
from orders
group by product_id 
order by [revenue] desc


-- Top 10 products by quantity sold.
select top 10 product_id,
    sum(quantity)[total_quantity]
from orders
group by product_id 
order by [total_quantity] desc


-- Revenue share by product
select 
    product_id,
    sum(total_amount)[revenue by product],
    sum(total_amount) * 100.0/
        (select sum(total_amount) from orders) as revenue_share_percentage
from orders
group by product_id 
order by [revenue by product] desc


-- Top 10 Products by Average Profit Margin
SELECT TOP 10
    product_id,
    count(order_id) as [total_orders],
    AVG(profit_margin) AS average_profit_margin
FROM orders
GROUP BY product_id
ORDER BY average_profit_margin DESC


-- Product Analysis by Number of Orders
select 
    product_id,
    count(order_id) [no. of orders]
from orders 
group by product_id
order by [no. of orders] desc



-- Category performance analysis
select
    category,
    sum(total_amount) [total revenue by category],
    sum(quantity) [total quantity by category],
    avg(profit_margin) [avg profit margin by category],
    sum(case when profit_margin < 0 then 1 else 0 end)
        as negative_margin_orders
from orders
group by category
order by [total revenue by category] desc


--Revenue share by Region
select
    region,
    sum(total_amount)[revenue by region],
    sum(total_amount) * 100.0/
        (select sum(total_amount) from orders) as revenue_share_percentage
from orders
group by region 
order by [revenue by region] desc


 -- Delivery performance by region
 select 
    region,
    avg(delivery_time_days) [avg delivery time],
    min(delivery_time_days) [minimum delivery time],
    max(delivery_time_days) [maximum delivery time],
    count(order_id) [total orders]
 from orders 
 group by region
 order by [total orders] desc

 
 -- Payment method analysis
select 
    payment_method,
    count(order_id) [total orders],
    sum(total_amount) [total revenue],
    avg(total_amount) [avg order value]
from orders
group by payment_method
ORDER BY [total orders] DESC 


-- Customer-wise One-time vs Repeat Classification
  select 
    customer_id,
    count(order_id) as  [total order],
  case  
    when count(order_id) = 1 then 'one-time'
    when count(order_id) > 1 then 'repeated'
  end as  [customer type]
  from orders
  group by customer_id 


  -- One-time vs Repeat Customer Count
  select
    customer_type,
    count(customer_id) [number of customers]
  from (
    select
        customer_id,
        count(order_id) [total order],
            case  
                when count(order_id) = 1 then 'one-time'
                when count(order_id) > 1 then 'repeated'
            end as customer_type
    from orders
    group by customer_id 
   ) as customer_summary
  group by [customer_type]


  -- Revenue Analysis by Customer Type
  SELECT 
    customer_type ,
    count(customer_id) as no_of_customers,
    sum(total_revenue) as total_revenue,
    avg(avg_order_value) as avg_order_value 
  from (
        select customer_id,
        sum(total_amount) as total_revenue,
        avg(total_amount) as avg_order_value,
       
        case
            when count(order_id) = 1 then 'one-time'
            when count(order_id) > 1 then 'repeated'
        end as customer_type
        from orders
        group by customer_id
        ) as customer_summary
    group by customer_type


 -- Customer age analysis
 select 
    customer_age,
    count(order_id) [total number of orders],
    sum(total_amount) [total revenue],
    avg(total_amount) [average order value] 
 from orders
 group by customer_age
 order by [total revenue] desc


 -- Customer Gender analysis
 select
    customer_gender,
    count(order_id) [total number of orders],
    sum(total_amount) [total revenue],
    avg(total_amount) [average order value]
 from orders 
 group by customer_gender
 order by [total revenue] desc


 -- Top 10 customers by revenue
select top 10
    customer_id,
    sum(total_amount) as [total_revenue],
    count(order_id) as [no. of orders],
    avg(total_amount) as [avg order value]
from orders
group by customer_id
order by total_revenue desc


-- Top 10 customers by no. of orders 
SELECT TOP 10
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue
FROM orders
GROUP BY customer_id
ORDER BY total_orders DESC;


-- Monthly Return Analysis by Year and Month
SELECT
    order_year,
    order_month,
    COUNT(order_id) AS total_orders,
    SUM(CASE
        WHEN returned = 1 THEN 1
        ELSE 0
    END) AS returned_orders,
    SUM(CASE
        WHEN returned = 1 THEN 1
        ELSE 0
    END) * 100.0 / COUNT(order_id) AS returned_percentage
FROM orders
GROUP BY order_year, order_month
ORDER BY order_year, order_month


 -- Return analysis by category
 select 
    category,
    count(order_id) [total number of orders],
    sum(case
        when returned = 1 then 1
        else 0
        end) as returned_orders,
    sum(case
        when returned = 1 then 1
        else 0
        end) * 100.0/ count(order_id) as return_percentage
 from orders 
 group by category
 order by return_percentage desc


 -- Return analysis by region
 select 
    region,
    count(order_id) [total no. of orders],
    sum(case
        when returned = 1 then 1 
        else 0
        end) as [no. of returned orders],
    sum(case
        when returned = 1 then 1
        else 0
        end) * 100.0 / count(order_id) as [return percentage]
from orders
group by region
ORDER BY [return percentage] DESC


-- Return Analysis by Region and Category
 select 
    region,
    category,
    count(order_id) [total no. of orders],
    sum(case
        when returned = 1 then 1 
        else 0
        end) as [no. of returned orders],
    sum(case
        when returned = 1 then 1
        else 0
        end) * 100.0 / count(order_id) as [return percentage]
from orders
group by region, category
order by region, [return percentage] desc


-- Delivery performance by category
select 
    category,
    avg(delivery_time_days) as [avg delivery days],
    count(order_id) as [no. of orders],
    sum(case
        when delivery_time_days >= 7 then 1
        else 0
        end) * 100.0 / count(order_id) as [percentage_of_late_deliveries]
from orders
group by category
order by [avg delivery days] desc


-- Delivery time distribution
select 
    delivery_time_days,
    count(delivery_time_days) [total orders]
from orders
group by delivery_time_days
order by [total orders] desc
       

-- Business Insights

/* 
 1. Monthly Sales Trend
 December 2024 recorded the highest monthly revenue, while September 2025 recorded the
 lowest monthly revenue.
 Recommendation: Maintain sufficient stock for high-demand products during December.
 Review the reasons for low revenue in September 2025 and consider targeted promotions to improve sales.


 2. Best-Selling Products
 Product analysis shows that Product ID 200645 is the most ordered product, while many
 products were ordered only once.
 Recommendation: Maintain adequate stock for high-demand products and review low-demand
 products to improve their visibility, pricing, or product details.


 3. Category Performance
 Category performance shows that Electronics generated the highest revenue, while Grocery
 generated the lowest revenue. Grocery also has a negative average profit margin.
 Recommendation: Review product costs, selling prices, and discount practices to identify the reasons for negative profit margins


 4. Region Performance
 The South region has the highest revenue, while the Central region has the lowest revenue.
 Recommendation: Improve marketing in the Central region and increase awareness through
 regional promotions and targeted advertising to reach more customers.


 5. Payment Method Usage
 Payment analysis shows that most orders are made using Credit Card, while Wallet is the
 least used payment method.
 Recommendation: Highlight the benefits of using Wallet and provide cashback or discounts
 to encourage more customers to use it.


 6. Top Customers
 Customer analysis shows that two customers placed the highest number of orders, with
 around 10 orders each.
 Recommendation: Offer gifts, special product benefits, or loyalty rewards to top customers
 to encourage repeat purchases.

 
 7. Delivery Performance
 The average delivery time is around 4 days, but many orders take 7 or more days for delivery.
 Recommendation: Identify the causes of late deliveries, such as warehouse delays, stock
 availability issues, or courier service problems, and improve the delivery process.


 8. Return Performance
 Return analysis shows that the Fashion category has the highest return percentage,
 while Grocery has the lowest. The North region has the highest return percentage,
 while the Central region has the lowest.
 Recommendation: Collect customer feedback, understand the reasons for returns, and improve product
 quality, size charts, and product descriptions, especially for Fashion products.
 */

