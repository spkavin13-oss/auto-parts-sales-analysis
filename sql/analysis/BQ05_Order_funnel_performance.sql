-- sale order funnel performance
create or replace view vw_order_funnel_performance as 
with order_stage as(
select order_id,
       case when order_status in ('Delivered','Shipped','Confirmed') then 1 else 0 end as confirmed,
	   case when order_status in ('Delivered','Shipped') then 1 else 0 end as shipped,
	   case when order_status = 'Delivered' then 1 else 0 end as delivered,
	   case when order_status = 'Cancelled' then 1 else 0 end as cancelled
from sales_orders
),
order_counts as(
select count(order_id) as total_orders,
       sum(confirmed) as confirmed_orders,
	   sum(shipped) as shipped_orders,
	   sum(delivered) as delivered_orders,
	   sum(cancelled) as cancelled_orders
from order_stage)
-- created temp table
select stage,totals,percentage
from order_counts cross join lateral (
        values
		('Total Orders',total_orders, 100.0),
		('Confirmed Orders',confirmed_orders,round(confirmed_orders*100.0/total_orders,1)),
		('Shipped Orders',shipped_orders, round(shipped_orders*100.0/total_orders,1)),
		('Delivered orders',delivered_orders,round(delivered_orders*100.0/total_orders,1)),
		('Cancelled Orders',cancelled_orders, round(cancelled_orders*100.0/total_orders,1))
) as metrics (stage,totals,percentage)
