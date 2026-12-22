select * from sales_orders;

--calculate avg order value and order volume  bby channel wise
select channel,
       count(order_id) as total_orders,
	   round(avg(total_amount),2) as avg_order_value
from sales_orders
where order_status = 'Delivered'
group by channel