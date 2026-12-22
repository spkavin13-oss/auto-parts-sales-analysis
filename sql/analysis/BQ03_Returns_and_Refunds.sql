-- Return rate by category and channel, and its dollar impact on net scales

Select * from returns;

select * from return_lines;

select * from sales_orders;

select * from parts;

select * from part_categories;

select * from sales_order_lines;

with return_orders as (
	select
		sol.*,
		so.channel,
		pc.category_name,
		case when r.status in ('Approved','Refunded') then True else False end as Return_status,
		case when r.status in ('Approved','Refunded') then rl.refund_amount else 0 end as return_amount
	from sales_order_lines sol join sales_orders so
		on so.order_id = sol.order_id and so.order_status ='Delivered'
	join parts p 
		on p.part_id = sol.part_id
	join part_categories pc
		on pc.category_id = p.category_id
	left join return_lines rl 
		on rl.order_line_id = sol.order_line_id
	left join returns r
		on r.return_id = rl.return_id
		
)
select 
	coalesce(channel, 'All Channels') as channels,
	coalesce(category_name,'All Category') as category_name,
 	count(*) as delivered_orders,
	count(*)filter(where return_status) as return_count,
	round(count(*)filter(where return_status) *100.0/count(*),2) as return_rate,
	sum(return_amount) as total_refund,
	round(sum(return_amount) *100.0 /sum(line_total),2) as refund_rate
from return_orders
group by grouping sets(
	(channel,category_name),
	(channel),
	(category_name))
order by 
	channel ,
	category_name
  