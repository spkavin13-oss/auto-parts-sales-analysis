--Find and list out warehouses by return rate
select * from returns;

select * from sales_orders;

select* from warehouses;

with return_details as(
	select
		w.warehouse_id,
		w.warehouse_name,
		count(so.order_id) as return_count
	from warehouses w join sales_orders so
		on so.warehouse_id = w.warehouse_id and so.order_status= 'Delivered'
	join returns r
		on r.order_id = so.order_id and r.status in ('Refunded','Approved')
	group by 
		w.warehouse_id,
		w.warehouse_name
)select 
	rd.warehouse_id,
	rd.warehouse_name,
	rd.return_count,
    count(so.order_id) as order_count,
	round((rd.return_count)*100.0/count(so.order_id),2) as return_rate
from return_details rd join sales_orders so
	on so.warehouse_id = rd.warehouse_id and so.order_status = 'Delivered'
group by 
	rd.warehouse_id,
	rd.warehouse_name,
	rd.return_count
order by return_rate desc