select campos
from libros;

--Todas las columnas de una TABLE_NAME
select *
from libros;

--seleccionar una columna 
select
	nombre --columna = nombre
from libros; 

select 
	nombre,
	sinopsis
from libros;

select 
	paginas,
	ano_de_publicacion,
	serie,
	isbn,
	idioma
from libros;

select 
	paginas 
	,ano_de_publicacion
	,serie 
	,isbn 
	--,idioma
from libros;

select *
from reservation
limit 1;

select *
from reservation
limit 10;

select
	customer_id,
	apartment_id
from reservation
limit 2;

select 
	nombre,
	ano_de_publicacion
from libros 
where ano_de_publicacion = 2016
limit 4;
--libros de un año de publicacion concreto
--año de publicación número entero 
-- 2016

select 
	nombre,
	ano_de_publicacion,
	autor_id
from libros 
where autor_id = 1;

select 
	nombre,
	ano_de_publicacion
from libros 
where autor_id = 1;

select 
	nombre,
	sinopsis
from libros 
where nombre = 'Los peces de la amargura';

select 
	nombre,
	sinopsis
from libros 
where nombre = 'los peces de la amargura';

select 
	nombre,
	sinopsis
from libros 
where nombre = 'Los peces de la amargura'
and paginas = 296
limit 1;

select 
	nombre,
	sinopsis,
	autor_id,
	ano_de_publicacion
from libros 
where nombre = 'La novia gitana'
or autor_id = 1
limit 2;

select *
from libros 
where ano_de_publicacion <= 2001;

select *
from libros 
where ano_de_publicacion > '01/01/1905';

select *
from libros 
where ano_de_publicacion > '01-01-1905';

select
	autor_id,
	nombre,
	tiempo_de_lectura
from libros 
where tiempo_de_lectura in ('9h', '10h');

select
	autor_id,
	nombre
from libros 
where nombre like 'La%';

select
	autor_id,
	nombre
from libros 
where nombre like '%a';

select
	autor_id,
	nombre
from libros 
where nombre like '%A';

select *
from customer
limit 1;

select 
	name,
	surname
from customer 
limit 5;

select 
	name as nombre,
	lower(name) as nombre_minuscula,
	upper(name) as nombre_mayuscula,
	surname as apellido
from customer 
limit 2;

select 
	nombre,
	upper(nombre) as nombre_mayuscula,
	autor_id 
from libros 
where upper(nombre) like 'LA%';