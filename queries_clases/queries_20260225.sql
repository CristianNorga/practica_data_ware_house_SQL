select column_name, data_type, character_maximum_length, column_default, is_nullable
  from INFORMATION_SCHEMA.COLUMNS
 where table_name = 'customer';


with sales_payment as (
select 
	sale_id,
	channel,
	sale_meta,
	sale_meta ->> 'payment_method' as payment_method,
	sale_meta ->> 'store_id' as store_id
from sales
),
clean_sales_payment as (
	select
		sale_id,
		channel,
		payment_method,
		split_part(store_id, '-', 1) as new_store_id
	from sales_payment
), payment_method_clean as (
select 
	sale_id,
	channel,
	payment_method,
	case 
		when channel = 'store' and payment_method = 'paypal' then 'virtual_card'
		when channel = 'online' and payment_method = 'cash' then 'cash on delivery'
		else payment_method
	end as new_payment_method,
	new_store_id
from clean_sales_payment
where new_store_id is not null
), final as (
select 
	sale_id,
	channel,
	payment_method,
	new_payment_method,
	case 
		when upper(payment_method) = 'CARD' and channel is null then 'Unknown'
		when upper(payment_method) = 'PAYPAL' and channel is null then 'online'
		when upper(payment_method) = 'CASH' and channel is null then 'store'
	else channel
	end as new_channel,
	new_store_id as province
from payment_method_clean
)
select 
	province,
	new_payment_method,
	count(sale_id) as total_sales
from final 
group by 1, 2 
order by province asc;

--3
with info_filtrada as (
	select 
		libro_id,
		nombre,
		tiempo_lectura
	from libros 
),
info_updated as (
	select 
		libro_id,
		nombre,
		tiempo_lectura,		--cast(split_part(tiempo_lectura, 'h', 1) as int) as nuevo_tiempo_lectura,
		split_part(tiempo_lectura, 'h', 1)::int as nuevo_tiempo_lectura
	from info_filtrada
	group by 1,2,3
), final as (
	select 
		libro_id,
		nombre,
		nuevo_tiempo_lectura,
		case 
			when nuevo_tiempo_lectura < 10 then 'short'
			when nuevo_tiempo_lectura between 10 and 20 then 'medium'
			when nuevo_tiempo_lectura > 20 then 'high'
			else 'Unknown'
		end as clasificacion_tiempo_lectura
	from info_updated
)
select 
	clasificacion_tiempo_lectura,
	count(libro_id) numero_libros
from final
group by 1 
order by 2 desc;

---store_id: VA-0102: 1: VA 2: 0102
--split_part(store_id, '-', 1)

--tiempo_lectura: 22h 1:22
--split_part(tiempo_lectura, 'h', 1)


--4
with unit_revenue as (
	select 
		libro_id,
		sale_amount,
		units_sold
	from sales
)
select 
	libro_id,
	round(sale_amount/units_sold,2) as price_unit
from unit_revenue
;

-- qué hace esta query?

WITH cte_customers AS ( 
SELECT customer_id, full_name, city 
FROM customer 
WHERE status = 'active' 
), 
cte_apartments AS ( 
SELECT a.apartment_id, a.city, a.bedrooms 
FROM apartments AS a 
WHERE a.is_active = TRUE
AND a.bedrooms >= 2 ) 
SELECT cus.city, 
COUNT(*) AS matches_in_city,
COUNT(DISTINCT cus.customer_id) AS customers_in_city, 
COUNT(DISTINCT apa.apartment_id) AS apartments_in_city 
FROM cte_customers AS cus 
INNER JOIN cte_apartments AS apa ON cus.city = apa.city
WHERE cus.city = 'Madrid'
GROUP BY cus.city HAVING COUNT(*) >= 5;

--Función de ventana
select *
from libros 
limit 5;

with base as (
	select 
		nombre,
		serie,
		updated_at
	from libros
), final as (
select 
	nombre,
	serie,
	updated_at,
	row_number() over(partition by nombre order by updated_at desc) as rn
from base 
)
select 
	nombre,
	serie,
	updated_at,
	rn
from final 
where rn = 1;

/*

select 
	nombre,
	serie,
	updated_at
from base 
qualify row_number() over(partition by nombre order by updated_at desc) = 1
;
*/
