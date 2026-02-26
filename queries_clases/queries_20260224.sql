--15
with info_cus as (
	select 
		customer_id,
		name 
	from customer
), 
info_apa as (
	select 
		apartment_id,
		location 
	from apartment 
),
info_res as (
	select 
		customer_id,
		apartment_id,
		start_date,
		end_date
	from reservation 
)
select 
	cus.name,
	apa.location,
	res.start_date,
	res.end_date
from info_cus as cus 
left join info_res as res 
on cus.customer_id = res.customer_id 
left join info_apa as apa 
on res.apartment_id = apa.apartment_id;

-- 16 
with info_reservas as (
	select 
		apartment_id,
		count(reservation_id) as total 
	from reservation 
	group by apartment_id 
)
select * from info_reservas
order by total desc
;


--- STRINGS 
--concat 
	select 
		nombre,
		concat('ES - ',nombre) as titulo_castellano
	from libros;

--like 
select 
	nombre 
from libros 
where upper(nombre) like '%A';

--upper/lower 

--length 
select 
	nombre,
	length(nombre) as longitud_caracteres
from libros 
order by 2 desc;

--trim
with base as (
select 
	apartment_id,
	concat(' ',location, ' ') as new_location
from apartment
)
select 
	apartment_id,
	new_location,
	rtrim(new_location) as clean_right_location,
	ltrim(new_location) as clean_left_location,
	trim(new_location) as clean_location
from base 
where trim(new_location) = 'Madrid'
;

--split_part (text, delimiter, position)
-- TEXTO
-- 01234 PYTHON
-- 1234 SQL
select 
	nombre,
	tiempo_lectura,
	split_part(tiempo_lectura, 'h', 1) as tiempo_lectura_nuevo
from libros;

--Cuánto tiempo de lectura conllevan todos los libros que pertenecen a una serie
--Resultado: serie, tiempo_lectura

--1 paso: filtrar los libros que no tienen serie -> reduce el volumen de información
--2 paso: conocer si existen registro duplicados -> trabajar con la información más reciente haciendo uso de updated_at
--3 paso: transformar la información de tiempo de lectura a número -> sumar las horas de lectura 

with info_filtrada as (
	select 
		nombre,
		tiempo_lectura,
		serie,
		updated_at
	from libros 
	where serie is not null
),
info_updated as (
	select 
		nombre,
		tiempo_lectura,
		serie,
		--cast(split_part(tiempo_lectura, 'h', 1) as int) as nuevo_tiempo_lectura,
		split_part(tiempo_lectura, 'h', 1)::int as nuevo_tiempo_lectura_int,
		max(updated_at) as mas_reciente
	from info_filtrada
	group by 1,2,3
), info_clean as (
	select 
		nombre,
		serie,
		avg(nuevo_tiempo_lectura_int) as avg_tiempo_lectura
	from info_updated
	group by nombre, serie
)
select 
	serie,
	round(sum(avg_tiempo_lectura), 2) as tiempo_lectura
from info_clean
group by serie
order by 2 desc;

--replace(text, from to)

select 
	nombre,
	tiempo_lectura,
	replace(tiempo_lectura, 'h', '') as new_tiempo_lectura
from libros;

--coalesce (text where null, key)
select 
	sale_id,
	channel,
	coalesce(channel, 'Unknown') as new_channel
from sales;


--JSON
--"payment_method": "card"
-- Clave : Valor

with sales_payment as (
select 
	sale_id,
	channel,
	sale_meta,
	sale_meta ->> 'payment_method' as payment_method
from sales
),
clean_sales_payment as (
	select
		sale_id,
		channel,
		payment_method		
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
	end as new_payment_method
from clean_sales_payment
)
select 
	channel,
	payment_method,
	new_payment_method,
	case 
		when upper(payment_method) = 'CARD' and channel is null then 'Unknown'
		when upper(payment_method) = 'PAYPAL' and channel is null then 'online'
		when upper(payment_method) = 'CASH' and channel is null then 'store'
	else channel
	end as new_channel
from payment_method_clean

-- En el channel store solo payment_method: cash o card o virtual_card
-- En el channel online solo payment_method: card o paypal or cash on delivery
-- En el channel NULL:
	-- card -> Unknown
	-- cash -> Store
	-- paypal -> Online
