--Deos promoted order value/volume outperformed non-promoted ,net of the discount given.

select * from sales_orders;

select
	case when promotion_id is not null then 'Promoted' else 'Non-Promoted' end as promo_category,
	count(*) as order_volume,
	round(avg(subtotal),2) as avg_gross_value,
	round(avg(discount_amount),2) as avg_discount_value,
	round(avg(total_amount),2) as avg_net_value
from sales_orders
where order_status = 'Delivered'
group by promo_category