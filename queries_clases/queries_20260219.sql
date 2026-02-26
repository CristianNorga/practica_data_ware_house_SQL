select 
	apartment_id,
	price,
	owner_id,
	location 
from apartment 
limit 5;

select 
	apartment_id,
	start_date
from reservation 
where customer_id = 2;

select 
*
from apt_amenity;

select distinct amenity_id
from apt_amenity
order by amenity_id desc;

select *
from reservation
limit 1;

select reservation_id,
customer_id,
start_date
from reservation
order by start_date asc;

select 
	min(start_date) as first_reservation,
	max(start_date) as last_reservation
from reservation;

select 
	customer_id,
	min(start_date) as first_reservation,
	max(start_date) as last_reservation
from reservation
group by customer_id
order by customer_id asc;

select 
	max(price) max_price,
	min(price) min_price
from apartment;

--cuál es el precio mínimo y el precio máximo de cada apartamento. 
--Queremos conocer si el precio del apartamento es siempre el mismo.
select 
	apartment_id,
	min(price) as min_price,
	max(price) as max_price
from apartment
group by apartment_id
order by apartment_id asc, max_price desc;

--Exploracion
select 
	count(*) as total,
	count(distinct name) as distinct_name
from customer;

select 
	count(*) as total,
	count(distinct customer_id) as distinct_customers
from reservation;

select 
	customer_id,
	apartment_id,
	count(*) as total_reservation
from reservation 
group by customer_id, apartment_id
order by customer_id asc, apartment_id asc;

--location: apartment
--customer + apartment por reservas
select *
from apartment
limit 1; 
--apartment_id, owner_id

select *
from reservation
limit 1;
--reservation_id, customer_id, apartment_id

select *
from reservation
inner join apartment
on reservation.apartment_id = apartment.apartment_id;

select 
	res.customer_id,
	res.apartment_id,
	count(res.*) as total,
	apa.location 
from reservation as res
inner join apartment as apa
on res.apartment_id = apa.apartment_id
group by res.customer_id, res.apartment_id, apa.location
order by customer_id asc;

--cuánto dinero ha recibido cada apartamento por las reservas que tiene
--tabla resultante: apartment_id, numero_total_reservas, revenue
select 
	reservation.apartment_id,
	count(reservation.apartment_id) as numero_total_reservas,
	sum(apartment.price) as revenue
from reservation 
inner join apartment 
on reservation.apartment_id = apartment.apartment_id 
group by reservation.apartment_id
order by reservation.apartment_id asc;

select 
	apa.apartment_id,
	apa.owner_id,
	res.reservation_id,
	res.price
from apartment as apa 
left join reservation as res
on apa.apartment_id = res.apartment_id;

--Muestra los apartment_id que tienen más de 3 reservas
--Resultado: apartment_id, numero_reservas

select 
	apartment_id,
	count(reservation_id) as numero_reservas
from reservation 
group by apartment_id
having count(reservation_id) > 3;

--Muestra los apartment_id que tienen un precio superior a 150 
--Resultado: apartment_id, price
select 
	apartment_id,
	price as total_price 
from apartment 
where price > 150
order by apartment_id asc;

select *
from apartment 
limit 5;

--Muestra los apartment_id que tiene un revenue superior a 450
--Resultado: apartment_id, revenue
select 
	res.apartment_id,
	count(res.reservation_id) as reserva,
	sum(apa.price) as revenue
from reservation as res
inner join apartment as apa 
on res.apartment_id = apa.apartment_id 
group by res.apartment_id
having sum(apa.price) >= 450;