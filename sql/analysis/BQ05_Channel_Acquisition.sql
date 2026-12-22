-- which aquision produce high value customers

select *
from retail_customers;

select * 
from sales_orders;

select rc.acquisition_channel,
       count(distinct rc.customer_id) as total_customers,
	   sum(so.total_amount)filter(where so.order_status = 'Delivered') as total_revenue,
	   round(sum(so.total_amount)filter(where so.order_status = 'Delivered')*1.0/
       count(distinct rc.customer_id),2) as revenue_per_customer
from retail_customers rc left join sales_orders so
on so.customer_id =rc.customer_id
group by rc.acquisition_channel
order by revenue_per_customer desc