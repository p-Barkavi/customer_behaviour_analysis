select * from customer limit 20

-- 1.what is the total revenue generated male vs female customer?
select gender,sum(purchase_amount)
from customer
group by gender

-- 2.which customer used a discount bill but still spend more that average purchase amount?
select customer_id,purchase_amount
from customer
where discount_applied='Yes' and purchase_amount>=(select avg(purchase_amount) from customer)

-- 3.which are top 5 products with the highest average review rating?
select item_purchased,ROUND(avg(review_rating::numeric),2) as avg_rating 
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5

-- 4.comapre the average purchase amount between standard and express shipping
select shipping_type,ROUND(avg(purchase_amount),2) as avg_amount
from customer 
where shipping_type in ('Express','Standard')
group by shipping_type

--5. do subscribed customer spend more?compare average spend and total revenue between subscriber and non subscriber?
select subscription_status,count(customer_id) as total_customer,sum(purchase_amount) as total_revenue,round(avg(purchase_amount),2) as avg_spend
from customer
group by subscription_status
order by total_revenue,avg_spend desc

-- 6.which 5 product have highest percentage of purchases with discount applied?
select item_purchased,round(100.0*sum(case when discount_applied='Yes' then 1 else 0 end)/count(*),2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5

-- 7.segment customer into new,Returning, and loyal based on their total number of previous purchases, and show the count of each segment
with customer_type as(
select customer_id,previous_purchases,
case when previous_purchases=1 then 'new'
when previous_purchases between 2 and 10 then 'returning'
else 'loyal'
end  as customer_segment
from customer
)

select customer_segment, count(*) as "number of customer"
from customer_type
group by customer_segment

-- 8.what are the top 3 most purchased products within each category
with item_counts as(
select category, item_purchased, count(customer_id) as total_orders,
ROW_NUMBER() over(partition by category order by count(customer_id) desc) as item_rank
from customer
group by category,item_purchased
)

select item_rank,category,item_purchased, total_orders
from item_counts
where item_rank<=3

--9. Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
select subscription_status,count(customer_id) as repeat_buyers 
from customer
where previous_purchases>5
group by subscription_status

--10. what is the revenue contribution of each age group?
select age_group,count(customer_id) as total_customer,sum(purchase_amount) as revenue_contribution
from customer 
group by age_group
order by age_group desc