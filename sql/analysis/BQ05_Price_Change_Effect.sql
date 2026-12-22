/*Analyze whether list price changes are associated with shifts in unit volume
by comparing sales volume 30 days before and after each price change.*/

select * from price_history;

select * from sales_order_lines;

select * from sales_orders;

with previous_price_table as(
	select part_id,
	       effective_date as change_date,
		   list_price as current_price,
		   lag(list_price) over(partition by part_id order by effective_date) as previous_price
	from price_history
),
price_change_table as(
	select *
	from previous_price_table
	where previous_price is not null and previous_price <> current_price
)
select pct.*,
	   round((pct.current_price - pct.previous_price) * 100.0 / pct.previous_price,2) as price_change_pct,
       coalesce (sum(sol.quantity) filter
	   (where so.order_date < pct.change_date and so.order_date >= pct.change_date - interval'30 days'),0) as volume_before,
	   coalesce(sum(sol.quantity) filter
	   (where so.order_date > pct.change_date and so.order_date <= pct.change_date + interval'30 days'),0) as volume_after
from price_change_table pct join sales_order_lines sol
	on sol.part_id = pct.part_id
join sales_orders so
	on so.order_id = sol.order_id and order_status = 'Delivered'
group by pct.part_id,
		 pct.change_date,
		 pct.current_price,
		 pct.previous_price
order by pct.part_id, pct.change_date