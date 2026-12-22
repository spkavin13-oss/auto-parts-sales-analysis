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