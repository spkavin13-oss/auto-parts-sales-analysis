 --category wise revenue perfomance and also for sub-category 
 select *
 from parts;
 select * 
 from part_categories;
--Anchor Query
select category_id,
       parent_category_id,
	   category_name
from part_categories
where category_level = 1;

with recursive category_tree as (
   select pc.category_id,  
	     pc.category_name,
		 pc.parent_category_id,
		 pc.category_id as parent_id,
		 pc.category_name as parent_name
   from part_categories pc
   where pc.category_level = 1 
union all
   select pc2.category_id,
   		  pc2.category_name,
          pc2.parent_category_id,
		  ct.parent_id,
		  ct.parent_name
   from part_categories pc2 join category_tree ct
   on pc2.parent_category_id = ct.category_id
) 
select* from category_tree;

--line items economy
select *
from parts;

select * 
from sales_order_lines;

select *
from sales_orders;

select * 
from price_history;

select sol.order_id,
       sol.Part_id,
	   p.category_id,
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
) ph on True;

-- final step revenue and profit margin
with recursive category_tree as (
   select pc.category_id,  
	     pc.category_name,
		 pc.parent_category_id,
		 pc.category_id as parent_id,
		 pc.category_name as parent_name
   from part_categories pc
   where pc.category_level = 1 
union all
   select pc2.category_id,
   		  pc2.category_name,
          pc2.parent_category_id,
		  ct.parent_id,
		  ct.parent_name
   from part_categories pc2 join category_tree ct
   on pc2.parent_category_id = ct.category_id
),
line_economy as(
select sol.order_id,
       sol.Part_id,
	   p.category_id,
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
)
select ct.category_name as sub_category,
	   ct.parent_name as parent_category,
	   sum(le.line_total) as revenue,
	   sum(le.line_total - le.cost_at_sale) as profit,
	   round(sum(le.line_total - le.cost_at_sale) * 100.0 / sum(le.line_total),2) as sales_margin
from category_tree ct join line_economy le
on le.category_id = ct.category_id 
group by ct.category_name,ct.parent_name
order by  sales_margin desc