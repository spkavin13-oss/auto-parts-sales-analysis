--compare OEM vs NON-OEM manufacturers by distinct parts sold,revenue,gross margin and margin percentage.

select *
from sales_orders;

select * 
from price_history;

select * 
from manufacturers;

select * from parts;

with line_economy as (
select sol.order_id,
       sol.Part_id,
	   p.category_id,
	   p.manufacturer_id,
	   sol.quantity,
	   sol.line_total,
	   ph.cost_price,
	   ph.cost_price * sol.quantity as cost_at_sale
from sales_order_lines sol join  parts p
on p.part_id = sol.part_id
join sales_orders so 
on so.order_id = sol.order_id and so.order_status ='Delivered'
join lateral(
  select ph.cost_price
  from price_history ph
  where ph.part_id = sol.part_id and ph.effective_date <= so.order_date
  order by ph.effective_date desc
  limit 1
) ph on True
), oem_table as(
select le.*,
        case when m.is_oem is true then 'OEM' else 'Non-OEM' end as oem_category
from line_economy le join manufacturers m 
on m.manufacturer_id=le.manufacturer_id
)
select oem_category,
       count(distinct part_id) as total_parts,
	   sum(line_total) as revenue,
	   sum(line_total - cost_at_sale) as margine,
	   round(sum(line_total - cost_at_sale) *100.0/sum(line_total),2) as margine_pct
from oem_table
group by oem_category