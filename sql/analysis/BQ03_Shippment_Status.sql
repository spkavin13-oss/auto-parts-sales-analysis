-- Shipment_status
select * 
from sales_orders;

-- various order status
select distinct order_status
from sales_orders;

--various shipment status
select * 
from shipments;

select distinct shipment_status
from shipments;

select *
from dealers;

select *
from retail_customers;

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