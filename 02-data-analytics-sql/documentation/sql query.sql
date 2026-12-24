---overal sales performance
SELECT
    (SELECT SUM(total_amount) FROM orders) AS total_revenue,
    (SELECT COUNT(*) FROM orders) AS total_transactions,
    (SELECT SUM(quantity) FROM order_details) AS total_items_sold,
    (SELECT ROUND(AVG(total_amount), 2) FROM orders) AS average_order_value,
    (SELECT MAX(total_amount) FROM orders) AS highest_transaction,
    (SELECT MIN(total_amount) FROM orders) AS lowest_transaction,
    (SELECT ROUND(AVG(item_count), 2)
     FROM (
         SELECT order_id, SUM(quantity) AS item_count
         FROM order_details
         GROUP BY order_id
     ) AS basket) AS average_items_per_order;

---monthly sales trend & growth performance
select
	to_char(month, 'TMMonth YYYY') as month,
	monthly_revenue,
	average_monthly_revenue,
	lag(monthly_revenue) over (order by month) as previous_monthly_revenue,
	round((monthly_revenue - lag(monthly_revenue) over (order by month))*100.0/nullif(lag(monthly_revenue) over (order by month), 0), 2) as mom_growth
from 
	(select
		date_trunc('month', order_date)::DATE as month,
		sum(total_amount) as monthly_revenue,
		round(avg(total_amount), 1) as average_monthly_revenue
	from orders
	group by date_trunc('month', order_date)
	) as monthly_sales
order by monthly_sales.month;

---product performance
select
	mm.item_name,
	sum(od.quantity) as item_sold,
	sum(od.subtotal) as product_revenue,
	round(sum(od.subtotal)*100.0/sum(sum(od.subtotal)) over(),2) as revenue_contribution
from master_menu mm
join order_details od on mm.item_id = od.item_id
group by mm.item_name
order by product_revenue desc;

---category performance
select
	mm.category,
	sum(od.quantity) as item_sold,
	sum(od.subtotal) as total_revenue,
	round(sum(od.subtotal)*100.0/sum(sum(od.subtotal)) over(), 1) as revenue_contribution,
	round(avg(subtotal),1) as avg_revenue
from master_menu mm
join order_details od on mm.item_id = od.item_id
group by mm.category;

---sales time analysis
---sales times
select
	extract(hour from order_time) as order_hour,
	sum(total_amount) as total_revenue,
	round(sum(total_amount)/count(order_id), 1) as aov,
	round(sum(total_amount)::numeric*100.0/sum(sum(total_amount)) over(),1) as revenue_contribution
from orders
where order_time is not null
group by order_hour
order by order_hour asc;
--- sales date
select
	to_char(order_date, 'FMDay') as day,
	count(order_id) as total_transaction,
	sum(total_amount) as total_revenue
from orders
group by to_char(order_date, 'FMDay'), extract(dow from order_date)
order by extract(dow from order_date) asc;

---sales channel performance
select
	order_type,
	count(order_id) as transaction,
	sum(total_amount) as revenue,
	round(sum(total_amount)::numeric*100.0/sum(sum(total_amount)) over(), 1) as revenue_contribution
from orders
group by order_type;
---popular menu
select * from (
select
	channel,
	item_name,
	total_quantity_sold,
	rank() over (partition by channel order by total_quantity_sold desc) as product_rank
	from
		(select
		o.order_type as channel,
		m.item_name,
		sum(od.quantity) as total_quantity_sold
	from orders o
	join order_details od on o.order_id = od.order_id
	join master_menu m on od.item_id = m.item_id
	group by channel, m.item_name) as product_sales
	) as ranked_products
	where product_rank <= 3
order by
	channel, product_rank;

---payment method analysis
select
	order_type,
	payment_method,
	count(payment_method) as total,
	sum(total_amount) as revenue,
	round(avg(total_amount), 1) aov,
	round(count(order_id)*100.0/sum(count(order_id)) over(partition by order_type), 2) as payment_distribution
from orders
where payment_method is not null
group by order_type, payment_method
order by order_type, total desc

---customer behavior
--- basket size
select
	basket_size,
	round(count(*)*100.0/sum(count(*)) over(), 2) as transaction_share,
	round(avg(basket_size), 2) as avg_basket_size
	from 
		(select
			o.order_id,
			sum(od.quantity) as basket_size
		from orders o
		join order_details od
			on o.order_id = od.order_id
		group by o.order_id) as basket
	group by basket_size
	order by basket_size;
--- single vs multi-item
select
	case
		when basket_size = 1 then 'Single-Item'
		else 'Multi-Item'
		end as basket_category,
	count(*) as total_transaction,
	round(count(*)*100.0/sum(count(*)) over(), 2) as transaction_share
	from 
		(select
			o.order_id,
			sum(od.quantity) as basket_size
		from orders o
		join order_details od
			on o.order_id = od.order_id
		group by o.order_id)
group by basket_category
order by total_transaction desc;
---average prudct category
select
	round(avg(total_item),2) as avg_product_variety
	from
		(select
			o.order_id,
			count(distinct od.item_id) as total_item
		from orders o
		join order_details od on o.order_id = od.order_id
group by o.order_id) as basket;

--- product combination analysis
select
	m1.item_name as product_1,
	m2.item_name as product_2,
	count(*) as total_transaction
from
	(select
		order_id,
		item_id,
		sum(subtotal) as total_revenue
	from order_details
	group by item_id, order_id
	) as a
join
	(select
		order_id,
		item_id,
		sum(subtotal) as total_revenue
	from order_details
	group by item_id, order_id
	) as b
	on a.order_id = b.order_id and a.item_id < b.item_id
join master_menu m1 on a.item_id = m1.item_id
join master_menu m2 on b.item_id = m2.item_id
group by m1.item_name, m2.item_name, a.total_revenue, b.total_revenue
order by total_transaction desc
limit 5;
	