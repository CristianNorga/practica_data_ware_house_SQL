--1 
select 
	'Customer - Airbnb' as type,
	name as nombre,
	surname as apellido,
	concat(name, ' ', surname) as nombre_completo,
	email as correo_electronico
from customer;

-- 2
select 
	apartment_id,
	lower(location) as location
from apartment 
where location = 'Madrid';

--3
select
	apartment_id,
	price 
from apartment 
where price > 140;

select 
	location,
	avg(price) as precio_medio,
	min(price) as precio_minimo,
	max(price) as precio_maxima
from apartment
group by 1;

--4
select 
	apartment_id
from apartment 
--where location in ('Barcelona', 'Valencia')
where location = 'Barcelona'
or location = 'Valencia';

--5
select 
	sum(price) as price_sum
from apartment;

--Por localización cuántos apartmentos hay y qué precio suman en total
select 
	location,
	count(apartment_id) as total_apartments,
	sum(price) as total_price,
	sum(price)/count(apartment_id) as precio_medio
from apartment
group by location;

--6
select 
	min(price) as price_min,
	max(price) as price_max
from apartment 
where location = 'Madrid';

--7
select 
	location,
	count(apartment_id) as total_apartments,
	count(*) as total
from apartment 
group by location;

--8
select 
	concat(cus.name, ' ', cus.surname) as nombre_cliente,
	count(res.reservation_id) as total_reservas
from reservation as res
left join customer as cus 
on res.customer_id = cus.customer_id 
group by cus.customer_id;


---consulta 
select 
count(libro_id) as total_libros 
from libros;

--9 
select 
	owner_id,
	count(apartment_id) as total_apartment
from apartment 
group by owner_id
order by owner_id asc;

--10
select 	
	location,
	max(price) as max_price
from apartment 
group by location ;

--11
select 
	location,
	count(apartment_id) as total_apartments 
from apartment 
group by location 
having count(apartment_id) > 2;

--12 
select 
	customer_id,
	count(reservation_id) as reservation_total 
from reservation 
group by customer_id 
having count(reservation_id) > 2 
order by customer_id desc;

--13 


select 
	location,
	min(price) as min_price
from apartment 
group by location 
having min(price) > 135;

--Common Table Expression CTE 
with base as (
	select 
		location,
		min(price) as min_price
	from apartment
	group by location 
)
select 
	location,
	min_price
from base
where min_price > 135
;

--14

select 
	concat(cus.name, ' ', cus.surname) as nombre_cliente,
	min(res.start_date) as fecha_minima
from customer as cus 
inner join reservation as res 
on cus.customer_id = res.customer_id
group by cus.customer_id, cus.name;

with info_customer as (
	select 
		customer_id,
		concat(name, ' ', surname) as nombre_cliente
	from customer
), 
info_reservation as (
	select 
		reservation_id,
		customer_id,
		min(start_date) as min_start_date 
	from reservation
	group by reservation_id, customer_id
)
select 
	cus.nombre_cliente,
	res.min_start_date 
from info_customer as cus 
left join info_reservation as res
on cus.customer_id = res.customer_id;

--15
--Mañana CTE

--16
--Mañana CTE

--Fecha y timestamp 

select 
	'2026-02-23' as today_date,
	'2026-02-23 21:01:04' as today_ts 

/*
entidad_date -> campo de fecha
entidad o registro _ at -> created_at, updated_at 

created_ts o updated_ts
*/

select 
	created_at,
	extract(year from created_at) as year,
	extract(month from created_at) as month,
	extract(dow from created_at) as day_of_week,
	extract(day from created_at) as day
from libros 
order by created_at asc;

select extract(year from created_at) as year,
count(distinct libro_id) as total_libros 
from libros 
group by 1;

select 
	date_trunc('hour', created_at) as creation_day,
	count(distinct libro_id) as total_libros
from libros 
group by 1;

with base as (
	select 
		date_trunc('hour', sale_ts) as sale_hour,
		count(distinct libro_id) as total_libros
	from sales
	group by 1
)
select 
	sale_hour,
	total_libros
from base
where total_libros > 1;

select 
	extract(dow from sale_ts) as day_of_the_week,
	count(distinct sale_id) as total_ventas,
	sum(units_sold) as total_libros
from sales 
group by 1 
order by 2 desc;

select 
	current_date as current_date,
	current_timestamp as current_ts;

select 2+2;

--Explicacion date_trunc
'2026-02-23'
truncar a año: '2026-01-01'
truncar a mes: '2026-02-01'
truncar a día: '2026-02-23'

'2026-01-04 01:23:09'
truncar a hora: '2026-01-04 01:00:00'
truncar a minuto: '2026-01-04 01:23:00'

