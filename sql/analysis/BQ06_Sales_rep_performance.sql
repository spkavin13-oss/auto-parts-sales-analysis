-- Sales Representatives performance.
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