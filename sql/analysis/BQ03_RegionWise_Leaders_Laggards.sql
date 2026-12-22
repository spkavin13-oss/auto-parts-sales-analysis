-- Regoin wise Leaders and Laggards
select* from sales_orders;
select* from dealers;
select* from retail_customers;

with regional_data as(
select so.channel,
       so.total_amount,
	   coalesce(d.region,rc.region) as region
from sales_orders so left join dealers d
on so.dealer_id = d.dealer_id
left join retail_customers rc
on  rc.customer_id = so.customer_id
)
select coalesce(region, 'Channel_total') as region,
	   sum(total_amount) filter(where channel='DEALER')as dealer,
	   sum(total_amount) filter(where channel='ONLINE')as online,
	   sum(total_amount) filter(where channel='RETAIL')as retail,
	   sum(total_amount)  as total_revenue
from regional_data
group by rollup(region)
order by grouping(region),total_revenue desc