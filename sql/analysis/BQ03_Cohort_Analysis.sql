--COHORT RETENTION
select *
from retail_customers;

select min(signup_date)
from retail_customers;

select max(order_date)
from sales_orders;

with cohort_months as (
select 
   generate_series(
         (select min(signup_date) from retail_customers),
		 (select max(order_date) from sales_orders),
		 INTERVAL '1 month' 
   )::date as cohort_month,
   (select max(order_date):: date from sales_orders) as last_order_month
),signup_months as (
select *,
	   (extract('year' from last_order_month)-extract('year' from cohort_month))*12 +
	   (extract('month' from last_order_month) - extract('month' from cohort_month)) as signup_scince_month
from cohort_months
),signup_month_table as (
select *,
       generate_series(1,signup_scince_month)as signup_scince 
from signup_months sm
),cohort_customers as (
select smt.cohort_month,
       smt.signup_scince,
	   rc.customer_id
from signup_month_table smt left join retail_customers rc
on smt.cohort_month =date_trunc('month',rc.signup_date)
),
total_cohort_customers as(
select *,
       count(customer_id)over(partition by cohort_month,signup_scince) as cohort_customer
from cohort_customers
),customer_orders as(
select tcc.*,
       count(so.*) as total_orders
from total_cohort_customers tcc left join sales_orders so
on date_trunc('month', so.order_date) = tcc.cohort_month + interval '1 month'*(tcc.signup_scince - 1) and
so.customer_id = tcc.customer_id
group by tcc.cohort_month,tcc.signup_scince,tcc.customer_id,tcc.cohort_customer
)
select cohort_month,
       signup_scince,
	   cohort_customer,
	   count(customer_id) as retained_customers,
	   round(count(customer_id)*100.0/cohort_customer,2) as retained_pct
from customer_orders
where total_orders != 0
group by cohort_month,signup_scince,cohort_customer
order by cohort_month,signup_scince,cohort_customer