--List all warehouses ranked by utilization rate (highest first)

select * from warehouses;

select * from sales_orders;

select
	w.warehouse_name,
	w.capacity_units ,
	count(so.order_id) as order_count,
	round(count(so.order_id)*100.0 /w.capacity_units,2) as utilization_rate
from warehouses w join sales_orders so 
	on so.warehouse_id = w.warehouse_id and so.order_status ='Delivered'
group by w.warehouse_name,
	     w.capacity_units
order by  utilization_rate desc