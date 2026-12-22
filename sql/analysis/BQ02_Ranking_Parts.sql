--Rank parts by revenue and calculate their cumulative contribution to total revenue,
--show top 100 parts by revenue

select * from parts;

select * from sales_order_lines;
with part_revenue as (
select p.part_id,
       p.part_name,
       sum(sol.line_total) as revenue
from parts p join sales_order_lines sol
on sol.part_id = p.part_id
join sales_orders so 
on so.order_id = sol.order_id and so.order_status ='Delivered'
group by p.part_id,p.part_name
), part_rank as (
select *,
       sum(revenue)over(order by revenue desc rows between unbounded preceding and current row) as running_revenue,
	   sum(revenue)over() as total_revenue,
	   row_number()over(order by revenue desc) as revenue_rank
from part_revenue
)
select revenue_rank,
       part_id,
	   part_name,
	   revenue,
	   round(running_revenue*100.0/total_revenue,2) as cumulative_pct
from part_rank
limit 100