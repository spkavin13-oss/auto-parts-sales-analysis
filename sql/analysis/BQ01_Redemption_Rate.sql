--Promo-code redemption rate and average  discount depth (discount_amount + subtotal) by promotion

Select * from promotions;

select * from sales_orders;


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