/*Quantify what promotional discounting is actually buying the business in incremental sales,
and how much return activity is eroding net revenue.*/

--BQ01 Promo-code redemption rate and average discount depth (discount_amount + subtotal) by promotion.

with total_orders as (
	select 
		count(*) as delivered_orders
	from sales_orders
	where order_status = 'Delivered'
)
select
	p.promotion_id,
	p.promo_code,
	p.discount_type,
	p.discount_value,
	count(so.order_id) as redemption_count,
	round(count(so.order_id)*100.0/ tot.delivered_orders,2) as redemption_rate,
	round(sum(so.discount_amount)*100.0/ sum(so.subtotal),2) as discount_depth
from promotions p left join sales_orders so
	on so.promotion_id = p.promotion_id and so.order_status = 'Delivered'
cross join total_orders tot
group by 
	p.promotion_id,
	p.promo_code,
	p.discount_type,
	p.discount_value,
	tot.delivered_orders
order by
	redemption_rate desc,
	discount_depth asc


/* 
1.High Redemption Rate ,Low Discount Depth		--> High Preffered
2.High Redemption Rate ,High Discount Depth  	--> 2nd
3.Low Redemption Rate ,Low Discount Depth 		-->3rd
4.Low Redemption Rate ,High Discount Depth 		--> 4th
*/

--BQ02 Does promoted order value/volume outperform non-promoted, net of the discount given?

select
	case when promotion_id is not null then 'Promoted' else 'Non-Promoted' end as promo_category,
	count(*) as order_volume,
	round(avg(subtotal),2) as avg_gross_value,
	round(avg(discount_amount),2) as avg_discount_value,
	round(avg(total_amount),2) as avg_net_value
from sales_orders
where order_status = 'Delivered'
group by promo_category

--BQ03  Return rate by category and channel, and its dollar impact on net sales (refund_amount).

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
--BQ04  Most common return reasons, and which products or channels concentrate them.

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