-- Revenue loss due to discount and cancelled order in prct
select * from sales_orders;

with calculated_revenue as(
select date_trunc('month',order_date)::date as month_start,
       sum(total_amount)as booked_revenue,
	   sum(total_amount)filter(where order_status = 'Cancelled') as cancelled_amount,
	   sum(discount_amount) filter(where order_status='Delivered') as discounted_amount,
	   sum(subtotal)filter(where order_status = 'Delivered') as gross_amount
from sales_orders
group by  month_start
order by month_start
)
select month_start,
       discounted_amount,
       round((discounted_amount*100)/ nullif(gross_amount,0),2) as dicscount_pct,
	   cancelled_amount,
	   round((cancelled_amount *100) / nullif(booked_revenue,0),2) as cancelled_pct
from calculated_revenue

	   