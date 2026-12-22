/*Consolidate FR-I through FR-6 into a small, reusable set of SQL views a Sales Operations
leadership audience could be handed directly — the deliverable the rest of this document builds toward.*/


--BQ01 Monthly Sales Performance Growth

create or replace view view_monthly_sales_performance as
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

--BQ02 Customer Segments

create or replace view vw_customer_segments as
with latest_data as(
select max(order_date)::date as business_last_order
from sales_orders),
customer_data as(
select customer_id,
       max(order_date)::date as customer_last_order,
	   count(*) as frequency,
	   sum(total_amount) as monetary
from sales_orders
where customer_id is not null
group by customer_id
),rfm_values as (
select cd.customer_id,
       ld.business_last_order-cd.customer_last_order as recency,
	   cd.frequency,
	   cd.monetary
from customer_data cd cross join latest_data ld
),rfm_score as(
select *,
       ntile(5)over(order by recency desc) as rscore,
	   ntile(5)over(order by frequency asc) as fscore,
	   ntile(5)over(order by monetary asc) as mscore,
	   ntile(10)over(order by monetary asc) as decile_value
from rfm_values
)
select customer_id,
       rscore+fscore+mscore as rfm_score,
	   case 
	       when rscore =5 and fscore=5 and mscore=5 then 'Champion'
		   when rscore >=5 and fscore>=3 then 'Loyal'
		   when rscore >=2 and fscore<=2 then 'Risk'
		   when rscore = 1 and fscore = 1 then 'Lost'
		   else 'Intermediate'
		   end as rfm_segment
from rfm_score
where decile_value = 10
order by rfm_score desc

--BQ03 Dealers Performance by Credit Utilization

create or replace view vw_dealers_performance as
with dealer_data as(
select d.dealer_id,
       d.dealer_tier,
	   d.credit_limit,
	   sum(so.total_amount) as total_revenue,
	   sum(so.total_amount)*100.0/ d.credit_limit as usage_credit
from dealers d left join sales_orders so
on so.dealer_id = d.dealer_id
where so.dealer_id is not null and so.order_status ='Delivered'
group by d.dealer_id,
       d.dealer_tier,
	   d.credit_limit
)
select dealer_tier,
       round(avg(credit_limit),2) as avg_credit,
	   round(avg(total_revenue),2) as avg_revenue,
	   round(avg(total_revenue)*100.0/nullif(avg(credit_limit),null),2) as credit_usage
from dealer_data
group by dealer_tier

--BQ04 Product & Category Performance
	-- A-Category

create or replace view vw_dealers_performance as
with dealer_data as(
select d.dealer_id,
       d.dealer_tier,
	   d.credit_limit,
	   sum(so.total_amount) as total_revenue,
	   sum(so.total_amount)*100.0/ d.credit_limit as usage_credit
from dealers d left join sales_orders so
on so.dealer_id = d.dealer_id
where so.dealer_id is not null and so.order_status ='Delivered'
group by d.dealer_id,
       d.dealer_tier,
	   d.credit_limit
)
select dealer_tier,
       round(avg(credit_limit),2) as avg_credit,
	   round(avg(total_revenue),2) as avg_revenue,
	   round(avg(total_revenue)*100.0/nullif(avg(credit_limit),null),2) as credit_usage
from dealer_data
group by dealer_tier

	--B-Product 

create or replace view vw_product_performance as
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

--BQ05 Sales Order Funnel Performance

create or replace view vw_product_performance as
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

--BQ06 Sales Representatives Performance

create or replace view vw_sales_Rep_performance as 
with emp_rnk as ( 
	select 
		e.employee_id,
		CONCAT(e.first_name,' ',e.last_name) as full_name,
		sum(so.total_amount) as sales_amount,
		dense_rank ()over(order by sum(so.total_amount) desc) as rnk
	from employees e join sales_orders so
		on so.employee_id = e.employee_id and so.order_status = 'Delivered'
	group by
		e.employee_id,
		CONCAT(e.first_name,' ',e.last_name)
	)
select *
from emp_rnk
where rnk <= 10
order by rnk,employee_id

--BQ07 Regional & Warehouse Performance
	--A-Regional Performance
create or replace view vw_regional_performance as
with region_wise as(
	select
		w.region,
		sum(so.total_amount)  as revenue,
		count(so.order_id) as order_count,
		round(sum(so.total_amount)*1.0/count(so.order_id),2) as avg_order_value
	from warehouses w join sales_orders so
		on so.warehouse_id = w.warehouse_id and so.order_status = 'Delivered'
	group by w.region
)
select *,
	dense_rank()over(order by avg_order_value desc) as rnk
from region_wise
limit 3

	--B-WareHouse Performance
create or replace view vw_warehouse_performance as
 select
	w.warehouse_name,
	w.capacity_units ,
	count(so.order_id) as order_count,
	round(count(so.order_id)*100.0 /w.capacity_units,2) as utilization_rate
from warehouses w join sales_orders so 
	on so.warehouse_id = w.warehouse_id and so.order_status ='Delivered'
group by w.warehouse_name,
	     w.capacity_units
order by  utilization_rate desc