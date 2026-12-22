--RFM segments for retail customers
select *
from sales_orders;

--to find frequency see the max order date in given data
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