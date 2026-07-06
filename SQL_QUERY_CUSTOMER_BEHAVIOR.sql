SELECT * FROM customer_behaviour.customer_data;

--- Selecting Database
use customer_behaviour;
-- revenue genrated by male/ female

--- Revenue by Gender

select gender, sum(purchase_amount) as revenue
from customer_data
group by gender;

--- Customers who used a discount AND still spent above the overall average purchase amount.
--- Useful for identifying high value customers who respond well to discounts.

select customer_id , purchase_amount
from customer_data
where discount_applied ='Yes' and purchase_amount > (select avg(purchase_amount) from customer_data)
;
 
--- Top 5 Items by Average Rating
 
SELECT 
    item_purchased, 
    ROUND(AVG(review_rating), 2) AS average_rating
FROM customer_data
GROUP BY item_purchased
ORDER BY average_rating DESC
LIMIT 5;

--- Average Purchase by Shipping Type
select shipping_type, round(avg (purchase_amount),2) AS Average
from customer_data
where shipping_type in( 'standard' , 'Express')
group by shipping_type
;

--- Revenue and Spending by Subscription Status
select subscription_status, 
count(customer_id) as total_customer,
round(avg(purchase_amount),2) as avg_spend,
sum(purchase_amount) as total_revenue
from customer_data
group by  subscription_status
order by total_revenue, avg_spend desc
;
 
--- Item purcahse( Top 5 items where discounts are applied most frequently)
select item_purchased ,
round(100* sum(case when discount_applied ='Yes' then 1 else 0 end)/ count(*),2) as discount_rate
from customer_data
group by item_purchased
order by discount_rate desc
limit 5
;


-- CTE
--- Count of customers in each segment — New, Returning, and Loyal — based on how many previous purchases they have made.

with customer_type as(select customer_id, previous_purchases,
CASE
	When previous_purchases= 1 then 'New'
    When previous_purchases between 2 and 10 then 'Returning'
    else 'Loyal'
    end as customer_segment
from customer_data)

select customer_segment, count(*) as' Number of Customers'
from customer_type
group by  customer_segment
;
 
 --- Top 3 Items per Category using window function, cte
 
 with item_counts as(
 select category, item_purchased,
 count(customer_id) as total_orders,
 row_number() over (partition by category order by count(customer_id) desc )as item_rank
 from customer_data
 group by category, item_purchased
 )
 select item_rank, category, item_purchased, total_orders
 from item_counts
 where item_rank <= 3;


--- Repeat Buyers by Subscription Status

select subscription_status,
count(customer_id) as Repeat_buyers
from customer_data
where previous_purchases > 5
group by subscription_status;

--- Total Revenue by Age Group
select age_group,
sum(purchase_amount) as total_revenue
from customer_data
group by age_group
order by total_revenue desc;

---- CONNECTING SQL TO POWERBI
select user, host, plugin from mysql.user;

select current_user();

create User 'powerbi_user'@'localhost' identified with mysql_native_password by 'powerbi_user';
Grant all privileges on *.* to 'powerbi_user'@'localhost' with grant option;
flush privileges;


