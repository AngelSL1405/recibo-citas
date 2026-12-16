# Ejercicio 2.5: Integridad Referencial en el Almacén Asignado (`Data_Warehouse_IJCOPI`)

Script ejecutable: [`sql/04-integridad-almacen.sql`](sql/04-integridad-almacen.sql).  
Evidencia real sobre `data_warehouse_cdmx`: [`../evidencias/p5_integridad_almacen.txt`](../evidencias/p5_integridad_almacen.txt).

## 1. Modelo dimensional y granularidad

- **Tablas de hechos:**
  - `fact_consumo_agua` (70,886 filas): **granularidad** = un renglón representa el consumo total y promedio de agua (doméstico, no doméstico y mixto, en m³) de **una colonia específica en un bimestre y año determinados** (1er semestre 2019).
  - `fact_clima`: **granularidad** = una observación meteorológica diaria de la Ciudad de México (temperatura y precipitación, 181 días).
- **Dimensiones:** `dim_ubicacion` (1,553 colonias/alcaldías), `dim_tiempo` (fechas, bimestres y años), `dim_indice_des` (grado de desarrollo socioeconómico) y `dim_ubicacion_adyacencia` (grafo de vecindad entre colonias).

## 2. Verificación de claves foráneas y riesgo en almacenes de datos

Al inspeccionar `pg_constraint` y ejecutar las consultas `LEFT JOIN ... WHERE dim.pk IS NULL`, se confirma que existen **0 registros huérfanos** en `fact_consumo_agua` respecto a `dim_ubicacion`, `dim_tiempo` y `dim_indice_des`, y las tres `FOREIGN KEY` se validan sin error al agregarse en una copia temporal (`fact_copia`).

**¿Por qué un Data Warehouse a veces omite FKs declarativas y qué riesgo corre?** En cargas masivas ETL (millones de filas por lote), validar cada clave foránea fila por fila penaliza el tiempo de inserción y bloquea índices; por ello algunos almacenes delegan la integridad al pipeline ETL. El riesgo es grave: un error silencioso en el ETL introduce hechos huérfanos que desaparecen en los `INNER JOIN` analíticos y distorsionan silenciosamente los totales reportados a dirección.
