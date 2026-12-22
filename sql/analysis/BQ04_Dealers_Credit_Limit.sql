--Delears credit limit, revenue, credit usage tire wise
select * 
from dealers;

select *
from sales_orders;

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