-- sales revenue MoM & YoY
-- MoM = (current month - previous month) *100 /previous month
-- YoY = (current month -  same month last year) *100 /same month last year

select *,
date_trunc('month',order_date) 
from sales_orders;
--Find monthly Revenue  
select
  date_trunc('month',order_date):: date as month_start,
  sum(total_amount) as revenue
from sales_orders
where order_status = 'Delivered'
group by month_start
order by month_start;

-- Create Month Spine
select 
  generate_series(
       (select min(order_date) from sales_orders),
	   (select max(order_date) from sales_orders),
	   interval '1 month'
  ) :: date;

  -- combining Month Spin with Monthly Revenue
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
  