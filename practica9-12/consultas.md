# Parte 3: Catálogo de Consultas SQL (Proyecto Propio y Almacén Asignado)

Todas las 27 consultas del proyecto propio se encuentran en [`consultas/`](consultas/) y se ejecutan automáticamente dentro del contenedor Docker (`evidencias/contenedor_p912.txt`).

| # | Archivo | Tema | Verificación de corrección |
|---|---|---|---|
| 1 | `01-proyeccion-distinct.sql` | Proyección / `DISTINCT` | Elimina combinaciones duplicadas de `(estado, prioridad)`. |
| 2 | `02-orden-multicolumna.sql` | `ORDER BY` multicolumna | Orden determinista por prioridad y fecha descendente. |
| 3 | `03-condicion-like.sql` | `LIKE` | Devuelve exactamente los 3 SKU de empaque (`EMP-001..003`). |
| 4 | `04-condicion-between-in.sql` | `BETWEEN` + `IN` | Filtra citas de la primera semana de noviembre en estados abiertos. |
| 5 | `05-condicion-null.sql` | `IS NULL` | Encuentra al operador `id=7` sin andén base (evitando el error `= NULL`). |
| 6 | `06-agregadas-nulos.sql` | Agregadas y `NULL` | Demuestra que `COUNT(*)=4` mientras `COUNT(id_anden_base)=3`. |
| 7 | `07-agregadas-estadisticas.sql` | `SUM/AVG/MIN/MAX` | Suma exacta de las 17 partidas cargadas en `cita_material`. |
| 8 | `08-agrupacion-having-proveedor.sql` | `GROUP BY` + `HAVING` | Filtra grupos con más de 1 cita (no se puede expresar en `WHERE`). |
| 9 | `09-agrupacion-where-vs-having.sql` | `WHERE` vs `HAVING` | `WHERE` filtra filas antes de agrupar (`COMPLETADA`); `HAVING` filtra totales > 150. |
| 10 | `10-agrupacion-rechazos.sql` | `GROUP BY` + `HAVING` | Identifica exactamente los SKU con merma real en descarga (`EMP-001`, `ACE-001`, `ELE-001`, `EMP-003`). |
| 11 | `11-reunion-interna.sql` | `INNER JOIN` | Solo devuelve las 8 citas que ya tienen recepción física. |
| 12 | `12-reunion-externa.sql` | `LEFT JOIN` | Conserva las 14 citas; las 6 sin recepción salen con `NULL` (las que `INNER JOIN` pierde). |
| 13 | `13-autoreunion.sql` | Self-join | Empareja citas distintas con mismo proveedor y andén sin duplicar espejo (`c1.id < c2.id`). |
| 14 | `14-reunion-multitabla.sql` | Join 5 tablas | Reconstruye el detalle completo de partida cruzando 5 relaciones normalizadas. |
| 15 | `15-conjuntos-union.sql` | `UNION` | Combina correos de proveedores activos y usuarios internos. |
| 16 | `16-conjuntos-except.sql` | `EXCEPT` | Muestra materiales nunca recibidos aún (`EMP-002`, `SEG-001`). |
| 17 | `17-subconsulta-where-escalar.sql` | Subconsulta escalar | Compara cada partida contra el promedio global. |
| 18 | `18-subconsulta-where-in.sql` | Subconsulta `IN` | Selecciona citas de proveedores con historial completado. |
| 19 | `19-subconsulta-where-all.sql` | Subconsulta `ALL` | Encuentra el máximo absoluto (`200.00`) funcionando incluso si hay empates. |
| 20 | `20-subconsulta-from-resumen.sql` | Subconsulta en `FROM` | Calcula el promedio de totales por cita (doble agregación). |
| 21 | `21-subconsulta-from-top-anden.sql` | Subconsulta en `FROM` | Andenes con carga por encima del promedio de citas por andén. |
| 22 | `22-correlacionada-exists.sql` | Correlacionada `EXISTS` | Proveedores con al menos una recepción con rechazo > 0. |
| 23 | `23-correlacionada-not-exists.sql` | Correlacionada `NOT EXISTS` | Andenes activos sin ninguna cita cancelada. |
| 24 | `24-correlacionada-todos.sql` | Correlacionada `∀` | Devuelve exactamente `1 | Empaques del Centro S.A.`. |
| 25 | `25-analitica-cte.sql` | CTE (`WITH`) | Calcula porcentaje exacto de cumplimiento recibido/programado por cita. |
| 26 | `26-analitica-ventana-rank.sql` | Ventana `DENSE_RANK()` | Clasifica los SKU más programados dentro de cada categoría. |
| 27 | `27-analitica-ventana-acumulado.sql` | Ventana `SUM() OVER` | Acumulado progresivo de unidades programadas día tras día. |

## Ejercicio 3.4: Consultas analíticas sobre el proyecto asignado (`Data_Warehouse_IJCOPI`)

Script ejecutable sobre `data_warehouse_cdmx`: [`pruebas/03-almacen-analitico.sql`](pruebas/03-almacen-analitico.sql). Incluye `RANK() OVER` por alcaldía, acumulado bimestral `SUM() OVER (PARTITION BY alcaldia ORDER BY bimestre)` y comparación colonia vs promedio de su alcaldía `AVG() OVER (PARTITION BY alcaldia)`. Los resultados concuerdan con el corte del primer semestre 2019 (70,886 hechos válidos) reportado en el manuscrito del proyecto.
