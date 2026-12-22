-- Most common return reasons, and which product or channel concentrate them

select * from returns;

select * from return_lines;

select * from sales_order_lines;

select * from sales_orders;

select * from parts;

--1.return reason
select
	r.reason,
	count(r.*) as return_count
from returns r
group by
	r.reason
order by return_count
limit 1;

--2. Return reason per Parts
select
	r.reason,
	p.part_id,
	count(r.*) as return_count
from returns r join return_lines rl
	on rl.return_id = r.return_id
join sales_order_lines sol
	on sol.order_line_id = rl.order_line_id
join parts p
	on p.part_id = sol.part_id
group by
	r.reason,
	p.part_id
order by return_count desc;

--3. Return per channel wise
select
	r.reason,
	so.channel,
	count(r.*) as return_count
from returns r join sales_orders so
	on so.order_id = r.order_id
group by
	r.reason,
	so.channel
order by return_count desc