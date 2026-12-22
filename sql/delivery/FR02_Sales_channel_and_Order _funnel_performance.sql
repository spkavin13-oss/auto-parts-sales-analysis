/*Compare how Dealer, Retail and Online actually perform, and trace the order lifecycle from
placement to delivery or cancellation.*/


--BQ01 Order-status funnel — what share of orders reach Confirmed, Shipped, and Delivered, and
--what share end in Cancelled?
--Funnel stage transition rates computed relative to
--total orders entering the pipeline, not just final-status counts.
 with order_stage as(
select order_id,
       case when order_status in ('Delivered','Shipped','Confirmed') then 1 else 0 end as confirmed,
	   case when order_status in ('Delivered','Shipped') then 1 else 0 end as shipped,
	   case when order_status = 'Delivered' then 1 else 0 end as delivered,
	   case when order_status = 'Cancelled' then 1 else 0 end as cancelled
from sales_orders
),
order_counts as(
select count(order_id) as total_orders,
       sum(confirmed) as confirmed_orders,
	   sum(shipped) as shipped_orders,
	   sum(delivered) as delivered_orders,
	   sum(cancelled) as cancelled_orders
from order_stage)
-- created temp table
select stage,totals,percentage
from order_counts cross join lateral (
        values
		('Total Orders',total_orders, 100.0),
		('Confirmed Orders',confirmed_orders,round(confirmed_orders*100.0/total_orders,1)),
		('Shipped Orders',shipped_orders, round(shipped_orders*100.0/total_orders,1)),
		('Delivered orders',delivered_orders,round(delivered_orders*100.0/total_orders,1)),
		('Cancelled Orders',cancelled_orders, round(cancelled_orders*100.0/total_orders,1))
) as metrics (stage,totals,percentage)

--BQ02 Average order-to-ship and order-to-delivery cycle time by channel, from shipments.
--Cycle time calculated per order and aggregated (avg/median), not derived from pre-aggregated numbers.

--calculate shipping cycle
with shipping_cycle as (
select so.order_id,
       so.channel,
	   so.order_date,
	   s.ship_date,
	   s.ship_date - so.order_date::date as shipping_days
from sales_orders so left join shipments s
on s.order_id = so.order_id
where s.ship_date is not null
order by shipping_days desc
),
--calculate delivery cycle

delivery_cycle as(
select so.order_id,
       so.channel,
	   so.order_date,
	   s.delivery_date,
	   s.delivery_date - so.order_date::date as delivery_days
from sales_orders so left join shipments s
on s.order_id = so.order_id
where s.delivery_date is not null
order by delivery_days desc
)

select sc.channel,
	   round(avg(sc.shipping_days),2)as avg_shipping_cycle,
	   percentile_cont(0.5)within group (order by shipping_days) as median_shipping_cycle,
	   round(avg(dc.delivery_days),2) as avg_delivery_cycle,
	   percentile_cont(0.5)within group (order by delivery_days) as median_delivery_cycle
from shipping_cycle sc left join delivery_cycle dc
on sc.order_id = dc.order_id
group by sc.channel

--BQ03 Shipment status distribution (Delayed /Returned) and its relationship to channel and region.
--Cancelled orders analysed as a distinct funnel exit, never merged into the Delivered denominator.

with shipping_details as(
select so.channel,
       coalesce(d.region,rc.region) as region,
	   s.shipment_status
from sales_orders so left join dealers d
 on d.dealer_id=so.dealer_id
left join retail_customers rc
 on rc.customer_id=so.customer_id  
left join shipments s 
 on s.order_id=so.order_id
 )
 select channel,
        region,
		count(*) as qualified_orders,
		count(*) filter (where shipment_status = 'Delayed') as delayed_orders,
		round(count(*) filter (where shipment_status = 'Delayed')*100.0/count(*),2) as delayed_pct,
		count(*) filter (where shipment_status = 'Returned') as returned_orders,
		round(count(*) filter (where shipment_status = 'Returned')*100.0/count(*),2) as returned_pct
from shipping_details
group by rollup(channel,region)
order by grouping(channel,region)

--BQ04 Channel-wise order conversion & cancellation rate

select channel,
       count(*) as total_orders,
       count(*)filter(where order_status in ('Confirmed','Delivered','Shipped') ) as converted_order,
	   round(count(*)filter(where order_status in ('Confirmed','Delivered','Shipped') )*100.0/count(*),2) as converted_pct,
	   count(*)filter(where order_status = 'Cancelled') as cancelled_orders,
	   round(count(*)filter(where order_status = 'Cancelled')*100.0/count(*),2) as cancelled_pct
from sales_orders
group by channel