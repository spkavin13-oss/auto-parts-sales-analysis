/*Turn the two customer masters — dealers and retail customers — into a segmentation the
business can actually act on.*/

--BQ01  RFM segments for retail custvers — who sits in the top decile?
-- RFM scored with quantile logic (NTILE), not arbitrary manual cutoffs.

with latest_data as(
select max(order_date)::date as business_last_order
from sales_orders),
customer_data as(
select customer_id,
       max(order_date)::date as customer_last_order,
	   count(*) as frequency,
	   sum(total_amount) as monetary
from sales_orders
where customer_id is not null
group by customer_id
),rfm_values as (
select cd.customer_id,
       ld.business_last_order-cd.customer_last_order as recency,
	   cd.frequency,
	   cd.monetary
from customer_data cd cross join latest_data ld
),rfm_score as(
select *,
       ntile(5)over(order by recency desc) as rscore,
	   ntile(5)over(order by frequency asc) as fscore,
	   ntile(5)over(order by monetary asc) as mscore,
	   ntile(10)over(order by monetary asc) as decile_value
from rfm_values
)
select customer_id,
       rscore+fscore+mscore as rfm_score,
	   case 
	       when rscore =5 and fscore=5 and mscore=5 then 'Champion'
		   when rscore >=5 and fscore>=3 then 'Loyal'
		   when rscore >=2 and fscore<=2 then 'Risk'
		   when rscore = 1 and fscore = 1 then 'Lost'
		   else 'Intermediate'
		   end as rfm_segment
from rfm_score
where decile_value = 10
order by rfm_score desc

--BQ02 An approximate CLV per customer and per segment.
-- Cohort retention is reported by signup month, months since signup, and retention percentage.

-- saving customer segments
create view customer_segment as 
with latest_data as(
select max(order_date)::date as business_last_order
from sales_orders),
customer_data as(
select customer_id,
       max(order_date)::date as customer_last_order,
	   count(*) as frequency,
	   sum(total_amount) as monetary
from sales_orders
where customer_id is not null
group by customer_id
),rfm_values as (
select cd.customer_id,
       ld.business_last_order-cd.customer_last_order as recency,
	   cd.frequency,
	   cd.monetary
from customer_data cd cross join latest_data ld
),rfm_score as(
select *,
       ntile(5)over(order by recency desc) as rscore,
	   ntile(5)over(order by frequency asc) as fscore,
	   ntile(5)over(order by monetary asc) as mscore,
	   ntile(10)over(order by monetary asc) as decile_value
from rfm_values
)
select customer_id,
       rscore+fscore+mscore as rfm_score,
	   case 
	       when rscore =5 and fscore=5 and mscore=5 then 'Champion'
		   when rscore >=5 and fscore>=3 then 'Loyal'
		   when rscore >=2 and fscore<=2 then 'Risk'
		   when rscore = 1 and fscore = 1 then 'Lost'
		   else 'Intermediate'
		   end as rfm_segment
from rfm_score;

--CLV
-- CUSTOMER LIFETIME VALUE = AOV (Average order value)*Purchase Frequency*Life span 
--AOV = Total Rrevenue / Total Orders
--purchase Frequency = Total Orders / Life Span
-- Life Span = Last order Date - First order Date

SELECT * 
FROM SALES_ORDERS;

create view clv_value as
with customer_orders as(
select customer_id,
       sum(total_amount) as total_revenue,
	   count(*) as total_orders,
	   round((max(order_date)::date - min(order_date)::date)*1.0/365,2) as life_span
from sales_orders
group by customer_id
),
clv_values as (
select customer_id,
       total_revenue*1.0/nullif(total_orders,0)as aov,
	   total_orders*1.0/nullif(life_span,0) as purchase_frequency,
	   life_span
from customer_orders
)
select customer_id,
       aov*purchase_frequency*life_span as clv
from clv_values;

select cs.rfm_segment,
       round(sum(c.clv),2) as clv_per_segments,
	   round(avg(c.clv),2) as avg_clv
from customer_segment cs join clv_value c
on c.customer_id=cs.customer_id
group by cs.rfm_segment

--BQ03 Cohort retention by signup month — what share of a cohort is still ordering N months on?
--Dealer tier analysis reconciles credit_limit against realised order value.

with cohort_months as (
select 
   generate_series(
         (select min(signup_date) from retail_customers),
		 (select max(order_date) from sales_orders),
		 INTERVAL '1 month' 
   )::date as cohort_month,
   (select max(order_date):: date from sales_orders) as last_order_month
),signup_months as (
select *,
	   (extract('year' from last_order_month)-extract('year' from cohort_month))*12 +
	   (extract('month' from last_order_month) - extract('month' from cohort_month)) as signup_scince_month
from cohort_months
),signup_month_table as (
select *,
       generate_series(1,signup_scince_month)as signup_scince 
from signup_months sm
),cohort_customers as (
select smt.cohort_month,
       smt.signup_scince,
	   rc.customer_id
from signup_month_table smt left join retail_customers rc
on smt.cohort_month =date_trunc('month',rc.signup_date)
),
total_cohort_customers as(
select *,
       count(customer_id)over(partition by cohort_month,signup_scince) as cohort_customer
from cohort_customers
),customer_orders as(
select tcc.*,
       count(so.*) as total_orders
from total_cohort_customers tcc left join sales_orders so
on date_trunc('month', so.order_date) = tcc.cohort_month + interval '1 month'*(tcc.signup_scince - 1) and
so.customer_id = tcc.customer_id
group by tcc.cohort_month,tcc.signup_scince,tcc.customer_id,tcc.cohort_customer
)
select cohort_month,
       signup_scince,
	   cohort_customer,
	   count(customer_id) as retained_customers,
	   round(count(customer_id)*100.0/cohort_customer,2) as retained_pct
from customer_orders
where total_orders != 0
group by cohort_month,signup_scince,cohort_customer
order by cohort_month,signup_scince,cohort_customer

--BQ04  How does dealer tier performance differ in terms Of average credit limit, average delivered
--revenue per dealer, and credit utilisation?

with dealer_data as(
select d.dealer_id,
       d.dealer_tier,
	   d.credit_limit,
	   sum(so.total_amount) as total_revenue,
	   sum(so.total_amount)*100.0/ d.credit_limit as usage_credit
from dealers d left join sales_orders so
on so.dealer_id = d.dealer_id
where so.dealer_id is not null and so.order_status ='Delivered'
group by d.dealer_id,
       d.dealer_tier,
	   d.credit_limit
)
select dealer_tier,
       round(avg(credit_limit),2) as avg_credit,
	   round(avg(total_revenue),2) as avg_revenue,
	   round(avg(total_revenue)*100.0/nullif(avg(credit_limit),null),2) as credit_usage
from dealer_data
group by dealer_tier

--BQ05  Which acquisition_channel produces the highest-value customers?

select rc.acquisition_channel,
       count(distinct rc.customer_id) as total_customers,
	   sum(so.total_amount)filter(where so.order_status = 'Delivered') as total_revenue,
	   round(sum(so.total_amount)filter(where so.order_status = 'Delivered')*1.0/
       count(distinct rc.customer_id),2) as revenue_per_customer
from retail_customers rc left join sales_orders so
on so.customer_id =rc.customer_id
group by rc.acquisition_channel
order by revenue_per_customer desc
