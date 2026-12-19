create table customer_details(
customer_id varchar(200) primary key,
customer_unique_id varchar(200),
customer_zip_code_prefix int,
customer_city varchar(150),
customer_state_full_name varchar(150)
);

create table orders_dataset(
order_id varchar(200) primary key,
customer_id varchar(200),
order_status varchar(100),
order_purchase_timestamp timestamp,
order_approved timestamp,
order_delivered_carrier_date timestamp,
order_delivered_customer_date timestamp,
order_estimated_delivery_date date,
foreign key (customer_id) references customer_details(customer_id)
);

 
create table order_review_dataset(
serial_num int primary key,
review_id varchar(200),
order_id varchar (200),
review_score int,
review_comment_title text,
review_comment_message text,
review_creation_date date,
review_answer_date date,
review_answer_time time,
foreign key (order_id)references orders_dataset(order_id)
);


create table order_payment(
serial_num int primary key,
order_id varchar(200),
payment_sequential int,
payment_type char(150),
payment_installments int,
payment_value numeric(10,2),
foreign key(order_id)references orders_dataset(order_id)
 );

create table seller_table(
 seller_id varchar primary key,
 seller_zip_code_prefix int,
 seller_city varchar(100),
 seller_state_name varchar(100)
 );
 
create table product_category(
product_category_name varchar(200)primary key,
product_category_name_english varchar(200)
);


create table product_table(
product_id varchar(200) primary key,
product_category_name varchar(200),
product_name_lenght int,
product_description_lenght int,
product_photos_qty int,
product_weight_g numeric,
product_length_cm numeric,
product_height_cm numeric,
product_width_cm numeric,
foreign key (product_category_name)references 
product_category(product_category_name)
);


 create table order_item_table(
 serial_num int primary key,
 order_id varchar(200),
 order_item_id int,
 product_id varchar(200),
 seller_id varchar(200),
 shipping_limit_date timestamp,
price numeric (10,2),
shipping_value decimal(8,2),
foreign key (order_id)references 
orders_dataset(order_id),
foreign key (seller_id)references 
seller_table(seller_id),
foreign key (product_id)
references 
product_table(product_id)
 );

 select order_id,
 order_item_id,
 product_id,
 seller_id,
 count(*) as count
 from  order_item_table
 group by order_id,
 order_item_id,
 product_id,
 seller_id 
 having count(*)>1;


select order_id,
 order_item_id,
 product_id,
 seller_id 
from order_item_table
where product_id 
 is null

--Total number of orders

select count(distinct order_id)as total_orders
 from orders_dataset;

--Total customers

select count(distinct customer_id) as total_customers
from customer_details;

-- Total sales

select sum(payment_value) as total_sales
from order_payment;

select sum(price) as total_sales
from order_item_table;


--Average order value

select sum(payment_value)/count(distinct order_id)as AOV
from order_payment;

 
--Number of orders by status

select order_status,count(*) as total_orders
from orders_dataset
group by order_status
order by total_orders desc;

--Top 10 products by sales

select p.product_id,sum(oi.price) as total_sales
from product_table p
join order_item_table oi
on p.product_id=oi.product_id
group by p.product_id
order by total_sales desc
limit 10;


--Customers + orders + payments

select customer_state_full_name,
count(distinct o.order_id)as total_orders,
sum(payment_value) as total_sales
from customer_details c
join orders_dataset o
on c.customer_id=o.customer_id
join order_payment p
on o.order_id=p.order_id
group by customer_state_full_name
order by total_orders desc;

--Top 10 product categories

select p.product_category_name,sum(oi.price)as total_sales
from product_table p
join 
order_item_table oi
on p.product_id=oi.product_id
group by p.product_category_name
order by total_sales desc 
limit 10;

--Number of products by category

select p.product_category_name,count(p.product_id) as num_of_products
from product_table p
group by p.product_category_name


--Average product price by category

select p.product_category_name, avg(price) as Avg_product
from 
product_table p
join
order_item_table oi
on p.product_id=oi.product_id
group by p.product_category_name
order by Avg_product desc

--Which categories have the highest number of orders?

select p.product_category_name,count(distinct oi.order_id)as total_orders
 from product_table p
 join order_item_table oi
 on p.product_id=oi.product_id
 group by p.product_category_name
 order by total_orders desc;
 
--Which categories generate high sales but low order volume

select p.product_category_name,
sum(oi.price)as total_sales,
count(distinct oi.order_id) as low_ordervolume
from product_table p
join order_item_table oi
on p.product_id=oi.product_id
group by p.product_category_name
having 
sum(oi.price)>(select avg(total_sales)
from(
 select p2.product_category_name,
 sum(oi2.price) as total_sales
 from product_table p2
join order_item_table oi2
on p2.product_id=oi2.product_id
group by p2.product_category_name
)s
)and 
count(distinct oi.order_id)<(
 select avg(category_orders)
 from(
select
 p3.product_category_name,
count(distinct oi3.order_id) as category_orders
FROM product_table p3
            JOIN order_item_table oi3
                ON p3.product_id = oi3.product_id
            GROUP BY p3.product_category_name
    )o
 )
  order by total_sales desc;

--Top 10 customers by spending

select o.customer_id,sum(p.payment_value) as spending
from orders_dataset o
join
order_payment p
on o.order_id=p.order_id
group by o.customer_id
order by spending desc
limit 10;

--Customers with more than 3 orders

select customer_id, 
count(distinct order_id) as total_order
from orders_dataset 
group by customer_id
having count(distinct order_id)>3;


--Average spending per customer

select o.customer_id,avg(p.payment_value) as avg_spending
from orders_dataset o
join 
order_payment p
on o.order_id=p.order_id
group by o.customer_id

--Number of customers by state

select customer_state_full_name,count(distinct customer_id) as num_of_cus
from customer_details
group by customer_state_full_name;

--Which state generates the highest sales

select c.customer_state_full_name,sum(p.payment_value)as total_sales
from customer_details c
join orders_dataset ord
on c.customer_id=ord.customer_id
join order_payment p
on p.order_id=ord.order_id
group by c.customer_state_full_name
order by total_sales desc
limit 1

--Which cities generate the highest sales

select c.customer_city,sum(p.payment_value) as total_sales
from customer_details c
join orders_dataset o
on c.customer_id=o.customer_id
join order_payment p
on o.order_id=p.order_id
group by c.customer_city
order by total_sales desc;


--Which payment method is most popular?

select payment_type,count(distinct order_id)as total_order
  from order_payment
  group by payment_type
  order by total_order desc
  limit 1;

--Sales by payment type

select payment_type,sum(payment_value) as sales
from order_payment
 group by payment_type;


 --Average payment value by payment type
 
 select payment_type,avg(payment_value) as sales
from order_payment
 group by payment_type;
 
 --Average number of installments by payment type

 select payment_type,avg(payment_installments) as sales
from order_payment
 group by payment_type;

-- What percentage of sales comes from credit cards

select round(sum(payment_value)*100.0/
(select sum(payment_value)from order_payment),2)||'%' as percentage
from order_payment
where payment_type='credit_card'

 --Average delivery time

select avg(order_delivered_customer_date-
order_purchase_timestamp)as avg_delivery_tym
from orders_dataset
where order_delivered_customer_date is not null;

--Which orders were delivered late?

select order_id
from orders_dataset
where order_delivered_customer_date>
order_estimated_delivery_date

--What percentage of orders were delivered late?


select round(late_order_count*100.0/total_order_count,
2)||'%' as delivered_late_percentage 
from(
select(
 select count(*)
from orders_dataset 
where order_delivered_customer_date>
order_estimated_delivery_date)
as late_order_count,
(select count(*)
from orders_dataset)
as total_order_count) as order_count ;


SELECT ROUND(
  (SELECT COUNT(*)
  FROM ORDERS_DATASET 
  WHERE ORDER_DELIVERED_CUSTOMER_DATE>
  ORDER_ESTIMATED_DELIVERY_DATE
  )*100.0/
  (SELECT COUNT(*)FROM ORDERS_DATASET),2
)||'%' DELIVERED_LATE_PERCENTAGE;


--Average delivery time by state

select c.customer_state_full_name,
avg(order_delivered_customer_date-order_purchase_timestamp) as avg_delivery 
from customer_details c
join orders_dataset o
on c.customer_id=o.customer_id
group by c.customer_state_full_name

--Which state has the longest delivery time

SELECT c.customer_state_full_name,
MAX(O.ORDER_DELIVERED_CUSTOMER_DATE-
O.ORDER_PURCHASE_TIMESTAMP) AS LONGHEST_DELIVERY_TIME
FROM CUSTOMER_DETAILS C
JOIN 
ORDERS_DATASET O
ON C.CUSTOMER_ID=O.CUSTOMER_ID
GROUP BY c.customer_state_full_name
ORDER BY LONGHEST_DELIVERY_TIME DESC 
LIMIT 1;


--Average review score

SELECT AVG(review_score)
		FROM
		order_review_dataset;

--Number of reviews by score

SELECT review_score,count(distinct review_id) as num_reviews
FROM order_review_dataset
group by review_score;

--Which states have the highest review scores

 SELECT c.customer_state_full_name, avg(r.review_score) as highest_states
 from customer_details c
 join 
 orders_dataset o
 on c.customer_id=o.customer_id
 join 
 order_review_dataset r
 on o.order_id=r.order_id
 group by c.customer_state_full_name
 order by highest_states desc;

--Do delayed orders have lower review scores

 SELECT
CASE
WHEN O.ORDER_DELIVERED_CUSTOMER_DATE>
O.ORDER_ESTIMATED_DELIVERY_DATE THEN 'DELAYED_ORDER'
ELSE 'ON_TIME'
END
AS DELIVERY_STATUS,
AVG(R.REVIEW_SCORE) AS AVG_REVIEW_SCORE
FROM ORDERS_DATASET O
JOIN ORDER_REVIEW_DATASET R
ON O.ORDER_ID=R.ORDER_ID
GROUP BY CASE
WHEN O.ORDER_DELIVERED_CUSTOMER_DATE>
O.ORDER_ESTIMATED_DELIVERY_DATE THEN 'DELAYED_ORDER'
ELSE 'ON_TIME'
END;

 --Find the top 3 sellers in each state

SELECT *
 FROM (
 SELECT s.seller_id,s.seller_state_name,
 ROW_NUMBER()OVER(PARTITION BY S.SELLER_STATE_NAME ORDER BY OI.PRICE DESC ) AS RANK 
 FROM SELLER_TABLE s 
 JOIN ORDER_ITEM_TABLE OI
 ON S.SELLER_ID=OI.SELLER_ID
 ) o
 WHERE RANK <=3;

--Calculate monthly sales


select extract(month from o.order_purchase_timestamp ) as month,
sum(p.payment_value) as total_revenue
from orders_dataset o
join order_payment p
on o.order_id=p.order_id
group by extract(month from o.order_purchase_timestamp )
order by month asc;

                                                
-- find the highest revenue-generating  customer in each month

with highest_revenue as
(
select customer_id,
extract (month from order_purchase_timestamp)as months,
sum(payment_value)as revenue 
from orders_dataset o
join order_payment op
on o.order_id=op.order_id
group by customer_id,
extract(month from order_purchase_timestamp)
),
RANKED AS (
select CUSTOMER_ID, months,revenue,
ROW_NUMBER() OVER(PARTITION BY MONTHS ORDER BY REVENUE DESC) AS HIGH_REVENUE_CUSTOMER 
FROM highest_revenue
)
SELECT CUSTOMER_ID,REVENUE,MONTHS
FROM RANKED 
WHERE HIGH_REVENUE_CUSTOMER= 1
ORDER BY MONTHS;

--Calculate month-over-month sales growth

with current_month as(
select 
extract(month from o.order_purchase_timestamp) as month,
sum(p.payment_value) as revenue
from orders_dataset o
join order_payment p
on o.order_id=p.order_id
group by extract(month from o.order_purchase_timestamp)
 )
 select
 month,
 revenue,
 lag(revenue) over(order by month ) as previous_revenue,
 round((revenue - lag(revenue) over(order by month))*100.0
 /lag(revenue) over(order by month),2)||'%'
 AS MOM_PERCENTAGE
 FROM CURRENT_MONTH
 ORDER BY MONTH;



--Calculate cumulative sales.


SELECT
o.order_id,
o.order_purchase_timestamp,
p.payment_value,
SUM(P.PAYMENT_VALUE)
OVER(order by O.order_purchase_timestamp
)AS CUMULATIVE_SALES
FROM orders_dataset O
JOIN order_payment P
ON O.ORDER_ID=P.ORDER_ID;

--Find customers whose spending is above average

with customer_spending as(
select o.customer_id,
sum(p.payment_value) as revenue
from orders_dataset o
join order_payment p
on o.order_id=p.order_id
group by o.customer_id
)
select customer_id,
revenue
from customer_spending
where revenue>(select avg(revenue) from customer_spending
)
order by revenue desc;

--Find the second-highest-selling category

WITH total_rev AS(
select product_category_name,
SUM(oi.Price)AS TOTAL_SALES
FROM PRODUCT_TABLE p
JOIN
ORDER_ITEM_table oi
on p.product_id=oi.product_id
group by product_category_name
),ranked as(
select product_category_name,total_sales ,
dense_rank()over(order by total_sales desc) as rank 
from total_rev
)
select product_category_name,
total_sales,
rank
from ranked
where rank=2;

--Find the top-selling product in each category.

CREATE PROCEDURE top_product_eachcategory()
LANGUAGE SQL
as $$
WITH total_rev AS(
select product_category_name,
SUM(oi.Price)AS TOTAL_SALES
FROM PRODUCT_TABLE p
JOIN
ORDER_ITEM_table oi
on p.product_id=oi.product_id
group by product_category_name
),ranked as(
select product_category_name,total_sales ,
dense_rank()over(partition by product_category_name  order by total_sales desc) as rank 
from total_rev
)
select product_category_name,
total_sales,
rank
from ranked
where rank=1
$$;



call top_product_eachcategory();

select *from top_product_eachcategory();