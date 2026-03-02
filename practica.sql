--#### Enunciado 1.

-- 1.1
select count(*) as total_quantity_flights
from flights;
-- utilizamos una funcion de tipo agregacion para contar todos los registros

-- 1.2
select count(distinct unique_identifier) as distinct_quantity
from flights;
-- reutilizamos la anterior query, pero agregamos el DISTINCT para omitir vuelos repetidos

-- 1.3
with
  grouped_flights
  as
  (
    select
      unique_identifier,
      count(*) as quantity
    from flights
    group by 1
  ),
  filtered_flights
  as
  (
    select *
    from grouped_flights
    where quantity > 1
  )
select count(*)
from filtered_flights;
-- en esta ocacion para llegar al resultado lo dividimos en 3 queries, primero agrupamos, posterior filtramos y por ultimo contamos la cantida de filas.


--#### Enunciado 2.

select
  unique_identifier,
  count(*) as quantity
from flights
group by 1
order by quantity desc;
-- agrupo nuevamente para tomar los vuelos que tienen mas registros

select
  *
from flights
where unique_identifier = 'B6-2289-20231011-AMS-JFK';
--in('IB-6824-20220714-GRU-MAD', 'IB-5391-20221130-VLC-PMI', 'AV-47-20211101-MAD-BOG', 'KL-988-20220801-LCY-AMS', 'B6-2289-20231011-AMS-JFK');
-- estudio/entiendo las columnas

select
  arrival_status
from flights
group by 1;
-- agrupo por el estado del vuelo para conocer los tipos de estados para psoterior buscar informacion de cada status

--EY: Early
--OT: On Time
--DY: Delayed,Retrasado
--CX: Cancelled
--NS: No Show / Next Stop,No presentado,"Dependiendo del sistema, suele indicar que la aeronave no llegó o el seguimiento se perdió/saltó a la siguiente escala."

-- 2.1
-- segun los vuelos consultados, lo que se alcanza a visualizar es que las columnas que cambian son: "arrival_status, local_actual_departure, local_actual_arrival, gmt_actual_departure, gmt_actual_arrival y delay_mins", 
-- donde las que estanr elacionadas a fechas cambian de una fecha puntal a NULL, delay_mins en algunos casos registra el delay positivo o negativo de un vuelo y por ultimo quien tiene mayor relevancia desde mi punto de
-- vista es "arrival_status", ya que en algunos casos coincide el estado con el delay_mins.


--#### Enunciado 3.

select
  created_at,
  updated_at
from flights
where unique_identifier = 'IB-100-20240124-MAD-JFK';

select
  count(*) total_rows_create_null
from flights
where created_at IS NULL;
-- tanto para created_at y updated_at hay una gran cantidad con valores nulos.

-- 3.1
-- con las ultimas queries se visualiza que no se cumple este punto, ya que un vuelo con diferentes registros repite la fecha de creacion.

-- 3.2
select
  count(*) total_rows
from flights
where created_at > updated_at;
-- created_at nunca es mayor que updated_at, por tanto se cumple este punto.


--#### Enunciado 4. 

CREATE OR REPLACE VIEW clean_flights
as
  with
    partition_flights
    as
    (
      select
        *,
        row_number() over(partition by unique_identifier order by flight_row_id desc) as rn
      from flights
    ),
    filtered_flights
    as
    (
      select
        flight_row_id,
        unique_identifier,
        local_departure,
        local_actual_departure,
        local_arrival,
        local_actual_arrival,
        gmt_departure,
        gmt_actual_departure,
        gmt_arrival,
        gmt_actual_arrival,
        departure_airport,
        arrival_airport,
        airline_code,
        delay_mins,
        arrival_status,
        created_at,
        updated_at
      from partition_flights
      where rn = 1
    )
  select *
  from filtered_flights;

select *
from clean_flights;

-- creamos una vista para mejorar la legibilidad/lectura de los queries siguientes. 
-- Esta vista se ha creado usando un CTE para separar la particion del filtrado.


--#### Enunciado 5.

-- 5.1 & 5.2
select
  count(*) total_rows_with_null
from clean_flights
where local_departure IS NULL;
--10

select
  count(*) total_rows_with_null
from clean_flights
where local_actual_departure IS NULL;
--49

--create or repalce clean_flights as 
with
  local_departure_fixed
  as
  (
    select
      *,
      case
			when local_departure is NULL then created_at
			else local_departure
		end as effective_local_departure
    from clean_flights
  ),
  --select 
  --	count(*) total_rows_with_null
  --from local_departure_fixed
  --where effective_local_departure IS NULL;
  local_actual_departure_fixed
  as
  (
    select
      *,
      case
			when local_actual_departure is NULL then effective_local_departure
			else local_actual_departure
		end as effective_local_actual_departure
    from local_departure_fixed
  )
select *
from local_actual_departure_fixed;
--select 
--	count(*) total_rows_with_null
--from local_actual_departure_fixed
--where effective_local_actual_departure IS NULL;

-- se ha agregado ambas columnas usando un CTE, con el motivo de separar la correcion por pasos, ya que local_actual_departure dependedia del ajuste de local_departure


--#### Enunciado 6.

--6.1. Qué estados de vuelo existen 
select
  arrival_status
from flights
group by 1;
-- anteriormente ya habia consultado los estados y son 5 (CX,DY,EY,NS,OT)

--6.2. Cuántos vuelos hay por cada estado 
select
  arrival_status,
  count(arrival_status) as total_per_flight
from clean_flights
group by 1;
--EY: 9
--OT: 95
--DY: 143
--CX: 5
--NS: 3


--¿Podrías decir qué significa las siglas de cada estado? 
-- Si, en el enunciado 2 ya habia consultado el significado, esto con el motivo de entender mejor la tabla
--EY: Early
--OT: On Time
--DY: Delayed
--CX: Cancelled
--NS: No Show / Next Stop


--#### Enunciado 7.

--7.1. De qué país despegan los vuelos 
select
  apo.country as country
from airports as apo
  left join clean_flights as cfl
  on apo.airport_code = cfl.departure_airport
group by 1;

select
  apo.country as country
from clean_flights as cfl
  right join airports as apo
  on cfl.departure_airport = apo.airport_code
group by 1;

--hay dos opciones para realizar la solucion, pero creeria que como flights es la identidad principal, se debe realizar a partir de ella.
--en cualquier opcion buscamos realizar el join priorizando la tabla airports para evitar nulls

--7.2. Cuántos vuelos despegan por país
select
  apo.country as country,
  count(*) as flights_by_country
from clean_flights as cfl
  right join airports as apo
  on cfl.departure_airport = apo.airport_code
group by 1;


--#### Enunciado 8. 


--8.1. Cuál es el delay medio por país 

select
  apo.country as country,
  avg(cfl.delay_mins) as delay_by_country
from clean_flights as cfl
  right join airports as apo
  on cfl.departure_airport = apo.airport_code
group by 1;
--reutilizamos el ultimo query, pero con la diferencia que utilizamos la funcion avg para sacar el promedio

--select * from clean_flights where departure_airport = 'MUC';

--8.2. Cuál es la distribución de estados de vuelos por país. 

select
  apo.country as country,
  count(case when cfl.arrival_status = 'EY' then 1 end) as early,
  count(case when cfl.arrival_status = 'OT' then 1 end) as on_time,
  count(case when cfl.arrival_status = 'DY' then 1 end) as delayed,
  count(case when cfl.arrival_status = 'CX' then 1 end) as cancelled,
  count(case when cfl.arrival_status = 'NS' then 1 end) as no_show,
  avg(cfl.delay_mins) as delay_by_country
from clean_flights as cfl
  right join airports as apo
  on cfl.departure_airport = apo.airport_code
group by 1;
-- reutilizamos el ultimo query, pero agregamos las nuevas columnas que cuentan condicionadas por cada estado.

--Extra: 
--Representa gráficamente la distribución de estados por país. Puedes dibujar un gráfico de 
--barras o representarlo como creas que mejor se visualiza. 

-- he realizado un diagrama que lo he guardado como diagrama_distribucion.png


--#### Enunciado 9. 

--El estado de vuelo por país y por época del año. Dado que no en todas las épocas del año 
--las condiciones climatólogicas son iguales, analiza si la estaciones del año impactan en el 
--delay medio por país. Considera la siguiente clasificación de meses del año por época: 
--● Invierno: diciembre, enero, febrero 
--● Primavera: marzo, abril, mayo 
--● Verano: junio, julio, agosto 
--● Otoño: septiembre, octubre, noviembre 
with
  local_departure_fixed as
  (
    select
      *,
      case
			when local_departure is NULL then created_at
			else local_departure
		end as effective_local_departure
    from clean_flights
  ),
  --select 
  --	count(*) total_rows_with_null
  --from local_departure_fixed
  --where effective_local_departure IS NULL;
  local_actual_departure_fixed as
  (
    select
      *,
      case
			when local_actual_departure is NULL then effective_local_departure
			else local_actual_departure
		end as effective_local_actual_departure
    from local_departure_fixed
  ), truncate_month as (
  select 
    *,
    case
      when extract(month from effective_local_departure) in (12, 1, 2) then 'Invierno'
      when extract(month from effective_local_departure) in (3, 4, 5) then 'Primavera'
      when extract(month from effective_local_departure) in (6, 7, 8) then 'Verano'
      when extract(month from effective_local_departure) in (9, 10, 11) then 'Otoño'
    end as season_year
  from local_actual_departure_fixed
)
select
  apo.country as country,
  tm.season_year,
  count(case when tm.arrival_status = 'EY' then 1 end) as early,
  count(case when tm.arrival_status = 'OT' then 1 end) as on_time,
  count(case when tm.arrival_status = 'DY' then 1 end) as delayed,
  count(case when tm.arrival_status = 'CX' then 1 end) as cancelled,
  count(case when tm.arrival_status = 'NS' then 1 end) as no_show,
  avg(tm.delay_mins) as delay_by_country
from truncate_month as tm
  right join airports as apo
  on tm.departure_airport = apo.airport_code
group by 1, 2;

--select
--  cfl.flight_row_id,
--  apo.country as country
--from clean_flights as cfl
--  left join airports as apo
--  on cfl.departure_airport = apo.airport_code
--where country is NULL;

--select * from clean_flights where flight_row_id = 960;	


-- para resolver este punto se reciclo el query del enunciado 5 para evitar null por falta de valores en la columna "local_departure"
-- adicional se reciclo el query del punto 8.2, pero cambiando el tipo de join a right join, ya que algunos registros tienen codigos de aeropuertos que no comparten.


--#### Enunciado 10. 

--10.1 explora con qué frecuencia se registran actualizaciones de cada vuelo y calcula la 
--frecuencia media de actualización por aeropuerto de salida. 
select
  departure_airport,
  count(
    CASE 
      WHEN updated_at IS NOT NULL AND created_at IS NOT NULL AND updated_at > created_at
        THEN 1 END
  ) as total_updates,
  avg(updated_at - created_at) as average_update_frequency
from clean_flights
group by 1;

--para este caso creamos un query, donde contamos unicamente los registros donde el updated_at es mayor a created_at, 
--ya que de esta manera deducimos que fue actualizado, ademas para obtener el promedio utilizamos la funcion avg para sacar el promedio.
--por ultimo agrupamos por aeropuerto de salida
--Nota: Tengo un debate interno, donde pensaba usar un promedio condicional, para evitar que el avg realice oepraciones con nulos, ya que aunque
--este motor de sql no tiene problemas, posiblemente otro si. Al menos para ester ejercicio, para que sea ams facil de leer, lo dejare asi.


--#### Enunciado 11. 
--Consistencia del dato. El campo unique_identifier identifica el vuelo y se construye con: 
--aerolínea, número de vuelo, fecha y aeropuertos. Para cada vuelo (último snapshot), 
--comprueba si la información del unique_identifier es consistente con las columnas del 
--dataset. 

--11.1. Crea un flag is_consistent. 
with
  local_departure_fixed as (
    select
      unique_identifier,
      airline_code,
      local_actual_departure,
      local_departure,
      departure_airport,
      arrival_airport,
      case
        when local_departure is NULL then created_at
        else local_departure
      end as effective_local_departure
    from
      clean_flights
  ),
  add_flight_number as (
    select
      *,
      split_part(unique_identifier, '-', 2) as flight_number
    from
      local_departure_fixed
  ),
  computed_unique_identifier as (
    select
      *,
      case
        when unique_identifier = concat(
          airline_code,
          '-',
          flight_number,
          '-',
          to_char(effective_local_departure, 'YYYYMMDD'),
          '-',
          departure_airport,
          '-',
          arrival_airport
        ) then true
        else false
      end as is_consistent
    from
      add_flight_number
  )
  --select * from computed_unique_identifier where is_consistent = false; 
  
  --para traer o generar la etiqueta se ha reciclado el query del enunciado 5, con algunos ligeros ajustes, donde evitamos 
  --la segunda etapa de correccion de local_actual_departure y especificamos las columnas necesarias para generar el
  --unique_identifier, ademas se agrega una nueva fase para extraer el numero de vuelo, ya que este dato no se encuentra en 
  --otra columna, por ultimo se agrega la nueva columna is_consistent, que se genera a partir de una comparacion entre el
  --unique_identifier y la concatenacion de las columnas mencionadas.
  
  --11.2. Calcula cuántos vuelos no son consistentes.
	--select
	--  count(*) as total_inconsistent_flights
	--from
	--  computed_unique_identifier
	--where
	--  is_consistent = false; 

-- para este caso, se ha creado un nuevo query, donde se cuenta el total de vuelos que no son consistentes utilizando la nueva columna is_consistent

  --11.3. Usando la tabla airlines, muestra el nombre de la aerolínea y cuántos vuelos no 
  --consistentes tiene.
  select
    air.name,
    count(*) as total_inconsistent_flights
  from
    computed_unique_identifier as cui
    join airlines as air
      on cui.airline_code = air.airline_code
  where
    cui.is_consistent = false
  group by
    air.name;
    
    -- para este caso se ha realizado un join entre la tabla computed_unique_identifier y airlines, con el motivo de traer el nombre de la aerolinea, ademas se recicla el anterior query para contar los vuelos inconsistentes.