--Regional & Warehouse performance 
create or replace view vw_regional_performance as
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