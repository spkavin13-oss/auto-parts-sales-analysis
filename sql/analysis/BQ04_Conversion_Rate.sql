--channel wise order conversion and cancellation rate
select *
from sales_orders;

select distinct order_status
from sales_orders;

select channel,
       count(*) as total_orders,
       count(*)filter(where order_status in ('Confirmed','Delivered','Shipped') ) as converted_order,
	   round(count(*)filter(where order_status in ('Confirmed','Delivered','Shipped') )*100.0/count(*),2) as converted_pct,
	   count(*)filter(where order_status = 'Cancelled') as cancelled_orders,
	   round(count(*)filter(where order_status = 'Cancelled')*100.0/count(*),2) as cancelled_pct
from sales_orders
group by channel