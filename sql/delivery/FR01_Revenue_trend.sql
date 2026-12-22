/* Revenue & sales Trend Analysis
 *Establish the top-line revenue baseline and show how it moves across channel,
 *Region and time - the number every module gets chacked against 
 */
 
 -- BQ01 Total recognised revenue by year and mont,with MoM and YoY growth.
with month_spine as (select 
  generate_series(
       (select min(order_date) from sales_orders),
	   (select max(order_date) from sales_orders),
	   interval '1 month'
  ) :: date as month_start
),
revenue_data as (
select
  date_trunc('month',order_date):: date as month_start,
  sum(total_amount) as revenue
from sales_orders
where order_status = 'Delivered'
group by month_start
order by month_start
)
select ms.month_start,
       rd.revenue,
	   coalesce(round((rd.revenue - lag(rd.revenue,1)over(order by ms.month_start))*100.0/
	   lag(rd.revenue)over(order by ms.month_start),2),0) as MoM_growrth,
	   coalesce(round((rd.revenue - lag(rd.revenue,12)over(order by ms.month_start))*100.0/
	   lag(rd.revenue,12)over(order by ms.month_start),2),0) as YoY_growrth
from month_spine ms left join revenue_data rd
on ms.month_start = rd.month_start

--BQ02 calculate avg order value and order volume  bby channel wise
select channel,
       count(order_id) as total_orders,
	   round(avg(total_amount),2) as avg_order_value
from sales_orders
where order_status = 'Delivered'
group by channel

--BQ03 Regoin wise Leaders and Laggards
with regional_data as(
select so.channel,
       so.total_amount,
	   coalesce(d.region,rc.region) as region
from sales_orders so left join dealers d
on so.dealer_id = d.dealer_id
left join retail_customers rc
on  rc.customer_id = so.customer_id
)
select coalesce(region, 'Channel_total') as region,
	   sum(total_amount) filter(where channel='DEALER')as dealer,
	   sum(total_amount) filter(where channel='ONLINE')as online,
	   sum(total_amount) filter(where channel='RETAIL')as retail,
	   sum(total_amount)  as total_revenue
from regional_data
group by rollup(region)
order by grouping(region),total_revenue desc

--BQ04 Revenue loss due to discount and cancelled order in prct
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