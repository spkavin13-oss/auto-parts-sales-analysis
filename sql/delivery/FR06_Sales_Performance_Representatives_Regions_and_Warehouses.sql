/*Rank internal sales performance by employee and warehouse to identify who is driving —
or dragging on — revenue */ 

--BQ01 List the top 10 sales representatives ranked by realised revenue.

with emp_rnk as ( 
	select 
		e.employee_id,
		CONCAT(e.first_name,' ',e.last_name) as full_name,
		sum(so.total_amount) as sales_amount,
		dense_rank ()over(order by sum(so.total_amount) desc) as rnk
	from employees e join sales_orders so
		on so.employee_id = e.employee_id and so.order_status = 'Delivered'
	group by
		e.employee_id,
		CONCAT(e.first_name,' ',e.last_name)
	)
select *
from emp_rnk
where rnk <= 10
order by rnk,employee_id

--BQ02 Rank top 3 regions based on average order value.

with region_wise as(
	select
		w.region,
		sum(so.total_amount)  as revenue,
		count(so.order_id) as order_count,
		round(sum(so.total_amount)*1.0/count(so.order_id),2) as avg_order_value
	from warehouses w join sales_orders so
		on so.warehouse_id = w.warehouse_id and so.order_status = 'Delivered'
	group by w.region
)
select *,
	dense_rank()over(order by avg_order_value desc) as rnk
from region_wise
limit 3
--BQ03 List all warehouses ranked by utilization rate (highest first)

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

--BQ04 Find and list out warehouses by return rate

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