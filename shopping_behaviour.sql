### DATA PREPARATION
-- creating schema 
create database shopping; 
use  shopping;

-- verifying the no. of records after importing using import wizard
select count(*) from cb;
select * from cb
limit 10;

-- to know the datatypes of attributes
describe cb;

-- altering the attributes names 
alter table cb change column MyUnknownColumn Index_No int primary key;
alter table cb change column `Customer ID` Customer_ID int ;
alter table cb change column `Item Purchased` Item_Purchased varchar(50);
alter table cb change column `Purchase Amount (USD)` Purchase_Amount_USD decimal(40,2);
alter table cb change column `Review Rating` Review_Rating decimal(5,1);
alter table cb change column `Subscription Status` Subscription_Status varchar(25);
alter table cb change column `Shipping Type` Shipping_Type varchar(30);
alter table cb change column `Discount Applied` Discount_Applied varchar(20);
alter table cb change column `Promo Code Used` Promo_Code_Used varchar(50);
alter table cb change column `Previous Purchases` Previous_Purchases int;
alter table cb change column `Payment Method` Payment_Method varchar(30);
alter table cb change column `Frequency of Purchases` Purchase_Frequency varchar(25);

-- fixing the datatypes (from text to varchar) for analysis
alter table cb modify column Gender varchar(20);
alter table cb modify column Category varchar(50);
alter table cb modify column Location varchar(50);
alter table cb modify column Color varchar(20);
alter table cb modify column Season varchar(20);


### DATA CLEANING
-- find missing values
select
sum(Index_No is null) as null_index,
sum(Customer_ID is null) as null_customer,
sum(Age is null) as null_age,
sum(Gender is null) as null_gender,
sum(Item_Purchased is null) as null_item,
sum(Category is null) as null_category,
sum(Purchase_Amount_USD is null) as null_amount,
sum(Location is null) as null_location,
sum(Color is null) as null_color,
sum(Season is null) as null_season,
sum(Review_Rating is null) as null_rating,
sum(Subscription_Status is null) as null_subscription,
sum(Shipping_Type is null) as null_shipping,
sum(Discount_Applied is null) as null_discount,
sum(Promo_Code_Used is null) as null_promo,
sum(Previous_Purchases is null) as null_previous,
sum(Payment_Method is null) as null_payment,
sum(Purchase_Frequency is null) as null_frequency
from cb;

-- detect blank columns/empty strings
select
sum(trim(Gender) = '') as blank_gender,
sum(trim(Item_Purchased) = '') as blank_item,
sum(trim(Category) = '') as blank_category,
sum(trim(Location) = '') as blank_location,
sum(trim(Color) = '') as blank_color,
sum(trim(Season) = '') as blank_season,
sum(trim(Subscription_Status) = '') as blank_subscription,
sum(trim(Shipping_Type) = '') as blank_shipping,
sum(trim(Discount_Applied) = '') as blank_discount,
sum(trim(Promo_Code_Used) = '') as blank_promo,
sum(trim(Payment_Method) = '') as blank_payment,
sum(trim(Purchase_Frequency) = '') as blank_frequency
from cb;

-- identify duplicates
select customer_id, item_purchased, count(*) as total_duplicates from cb
group by customer_id, item_purchased
having count(*) > 1;

-- remove meaningless data
delete from cb where age < 10 OR age > 100;

-- remove outliers
select min(Purchase_Amount_USD), max(Purchase_Amount_USD) from cb;  
#No statistical outliers detected in purchase_amount_usd based on distribution analysis. All values fall within expected retail spending range.

-- standardizing the data
-- Remove extra spaces
update cb set Gender = trim(Gender);
update cb set Item_Purchased = trim(Item_Purchased);
update cb set Category = trim(Category);
update cb set Location = trim(Location);
update cb set Color = trim(Color);
update cb set Season = trim(Season);
update cb set Subscription_Status = trim(Subscription_Status);
update cb set Shipping_Type = trim(Shipping_Type);
update cb set Discount_Applied = trim(Discount_Applied);
update cb set Promo_Code_Used = trim(Promo_Code_Used);
update cb set Payment_Method = trim(Payment_Method);
update cb set Purchase_Frequency = trim(Purchase_Frequency);

-- verify normalization
select distinct Gender from cb order by Gender;
select distinct Item_Purchased from cb order by Item_Purchased;
select distinct Category from cb order by Category;
select distinct Location from cb order by Location;
select distinct Color from cb order by Color;
select distinct Season from cb order by Season;
select distinct Subscription_Status from cb order by Subscription_Status;
select distinct Shipping_Type from cb order by Shipping_Type;
select distinct Discount_Applied from cb order by Discount_Applied;
select distinct Promo_Code_Used from cb order by Promo_Code_Used;
select distinct Payment_Method from cb order by Payment_Method;
select distinct Purchase_Frequency from cb order by Purchase_Frequency;

### EXPLORATORY DATA ANALYSIS (EDA)
-- avg amount spent on per order and total orders placed
select count(distinct customer_id) as total_customers from cb;
select avg(purchase_amount_usd) as avg_amount_per_order from cb;

-- TOTAL SALES
select sum(purchase_amount_usd) from cb;

-- which age group shops more 
select 
case 
 when age < 20 then 'Teen'
 when age between 20 and 35 then 'Young Adults'
 when age between 36 and 55 then 'Middle Age'
 else 'Senior Citizen'
end as age_group,
COUNT(*) as total_customers from cb
group by age_group
order by total_customers desc;

-- which category is more popular
select category, count(*) as total_orders from cb
group by category
order by total_orders desc;

-- which gender generates more revenue
select gender, sum(purchase_amount_usd) as total_revenue from cb
group by gender;

-- which payment mode is mostly used
select payment_method, count(*) as most_frequent_paymentmode from cb
group by payment_method
order by most_frequent_paymentmode desc;

### Data Analysis
-- do discounts actually increase spending?
select discount_applied, round(avg(purchase_amount_usd),2) as avg_amt_spend, count(*) as total_orders from cb
group by discount_applied;

-- does faster delivery improves ratings
select shipping_type, round(avg(review_rating),2) as avg_rating, count(*) as orders from cb
group by shipping_type
order by avg_rating desc;

-- are subscribed users more valuable ?
select subscription_status, round(avg(purchase_amount_usd),2) avg_spend, count(*) orders from cb
group by subscription_status;

-- In which season, which category products have been sold more?
select Season, Category, sum(Purchase_Amount_USD) as Total_Sales from cb
group by Season, Category
order by Season, Total_Sales desc;

-- who generate more money frequent / rare customers?
select purchase_frequency, round(avg(purchase_amount_usd),2) as avg_spend, count(*) as orders, round(sum(purchase_amount_usd),2) as revenue from cb
group by purchase_frequency
order by revenue desc;

-- product pricing strategy  
select category, round(avg(purchase_amount_usd),2) as avg_price, round(avg(review_rating),2) as avg_rating, count(*) as orders from cb
group by category
order by avg_price desc; 

-- which place generates more revenue
select location, sum(purchase_amount_usd) as total_sales, count(*) as orders from cb
group by location
having orders > 40
order by total_sales desc;

### CUSTOMER SEGMENTATION
select
case
when previous_purchases = 0 then 'New Customer'
when previous_purchases between 1 and 10 then 'Occasional Buyer'
when previous_purchases between 11 and 30 then 'Regular Buyer'
else 'Loyal Buyer'
end as customer_type, count(*) customers from cb
group by customer_type
order by customers desc;

-- CUSTOMER CHURN RISK DETECTION (finding the behavioural pattern)
select customer_id, purchase_frequency, subscription_status, previous_purchases,
case
when purchase_frequency in ('Annually','Quarterly')
and subscription_status = 'No'
and previous_purchases < 5
then 'High Risk'
when purchase_frequency in ('Monthly')
and previous_purchases between 5 and 15
then 'Medium Risk'
else 'Low Risk'
end as churn_risk from cb;



























