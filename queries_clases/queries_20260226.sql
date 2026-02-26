--1 Libros más vendido por autor

with info_sales as (
	select 
		libro_id,
		units_sold
	from sales
), info_libros as (
	select 
		libro_id,
		autor_id,
		nombre 
	from libros
), info_ventana as (
	select 
		li.autor_id,
		li.nombre,
		sum(sa.units_sold) as numero_vendidos,
		row_number() over(partition by li.autor_id order by sum(sa.units_sold) desc) as rn 
	from info_libros as li 
	inner join info_sales as sa 
	on li.libro_id = sa.libro_id 
	group by autor_id, nombre
)
select *
from info_ventana
where rn = 1;
;



----
select *
from libros 
where nombre = 'La novia gitana';

select *
from sales 
where libro_id in (
	select libro_id
	from libros 
where nombre = 'La novia gitana'
);



--2 Autor más vendido por provincia

with info_sales as (
	select
		split_part(invoice_id, '-', 1) as provincia,
		--left(invoice_id, 2) as provincia,
		units_sold,
		libro_id
	from sales 
), info_autores as (
	select 
		autor_id,
		nombre 
	from autores
), info_libros as (
	select 
		libro_id,
		autor_id
	from libros
), info_libros_sales as (
	select
		info_sales.provincia,
		info_libros.autor_id,
		sum(info_sales.units_sold) as ventas 
	from info_sales
	left join info_libros 
	on info_sales.libro_id = info_libros.libro_id
	group by 1,2
), info_ranked as (
	select 
		*,
		row_number() over(partition by provincia order by ventas desc) as rn
	from info_libros_sales
)
select * from info_ranked
where rn = 1
;




with info_sales as (
    select 
        libro_id,
        units_sold, 
        split_part(invoice_id,'-',1) as location
    from 
        sales
),info_libro as (
    select 
        autor_id,
        libro_id
    from libros
),
info_union as (
    select 
        li.autor_id,
        sum(sa.units_sold) as total_unidades_vendida,
        sa.location,
        row_number() over(partition by sa.location order by sum(sa.units_sold) desc) as rn
    from info_sales sa
    left join info_libro li 
    on sa.libro_id = li.libro_id
    group by 1,3
)

select 
    location,
    autor_id,
    total_unidades_vendida
from info_union
where rn = 1;





--Alternativa provincia desde store_id
with base as (
    select
        lib.autor_id,
        aut.nombre as nombre_autor,
        sal.libro_id as venta_libro_id,
        sal.units_sold,
        sal.sale_meta,
        sal.sale_meta ->> 'store_id' as store_id
from libros as lib
left join autores as aut
on lib.autor_id = aut.autor_id
left join sales as sal
on lib.libro_id = sal.libro_id
),
filtro as(
    select
        autor_id,
        nombre_autor,
        left(store_id, 2) as ciudad,
        sum(units_sold) as unidades
    from base
    group by  autor_id, nombre_autor,ciudad
),
rownumber as(
    select
        nombre_autor,
        unidades,
        ciudad,
        row_number() over(partition by ciudad order by unidades desc) as rn
    from filtro
)
select 
    nombre_autor,
    unidades,
    ciudad,
    rn
from rownumber 
where rn = 1 and ciudad is not null;

--3 Última venta de cada autor

with base as (
	select 
		sale_id,
		libro_id,
		sale_ts
	from sales
),
info_ventas as (
	select 
		bas.sale_id,
		bas.libro_id,
		lib.autor_id,
		bas.sale_ts
	from base as bas 
	inner join libros as lib 
	on bas.libro_id = lib.libro_id
),
final as (
	select 
		autor_id,
		libro_id,
		sale_id,
		sale_ts,
		row_number() over(partition by autor_id order by sale_ts desc) as rn
	from info_ventas 
)
select *
from final
where rn = 1
;

--Lag

with base as (
	select 
		libro_id,
		nombre,
		created_at,
		updated_at
	from libros
),
info_duplicated as (
	select libro_id,
	count(distinct updated_at) as uniq_updated
	from libros 
	group by 1
	having count(distinct updated_at) >1
)
select 
	libro_id,
	nombre,
	updated_at,
	lag(updated_at) over(partition by libro_id order by updated_at desc) as after_updated_at,
	(updated_at - lag(updated_at) over(partition by libro_id order by updated_at desc))/ 30 as dif_updated
 from base 
where libro_id in (select distinct libro_id from info_duplicated)
;

--qué hace esta query?
WITH q1_invoices AS 
( SELECT i.invoice_id, i.customer_id, i.month, i.invoice_date 
FROM invoice i 
WHERE EXTRACT(MONTH,i.month) IN (1, 2, 3) ) 
SELECT c.customer_id, 
c.name, 
COUNT(q.invoice_id) AS facturas_q1, 
CASE WHEN COUNT(q.invoice_id) >= 3 THEN 'Cliente activo' 
WHEN COUNT(q.invoice_id) BETWEEN 1 AND 2 THEN 'Cliente ocasional' ELSE 'Sin facturas Q1' END AS clasificacion 
FROM q1_invoices q, customer c
WHERE q.customer_id = c.customer_id
GROUP BY c.customer_id, c.name 
ORDER BY facturas_q1 DESC, c.name;