# Ejercicio 3.3: Medición de Rendimiento e Índices (100,000 renglones)

Script ejecutable dentro del contenedor: [`pruebas/02-rendimiento-100k.sql`](pruebas/02-rendimiento-100k.sql).  
Salidas reales de `EXPLAIN ANALYZE` capturadas en PostgreSQL 16: [`evidencias/contenedor_p912.txt`](evidencias/contenedor_p912.txt).

## Diseño del experimento
1. Se genera la tabla `log_eventos_cita` con **100,000** registros sintéticos del dominio (`generate_series(1, 100000)`).
2. **Antes del índice:** `EXPLAIN ANALYZE` sobre `WHERE estado_evento = 'CANCELADA' AND fecha_evento = DATE '2026-06-15'` ejecuta **`Seq Scan`** recorriendo los 100,000 renglones.
3. **Después del índice + `ANALYZE`:** Al crear `CREATE INDEX idx_log_eventos_estado_fecha ON log_eventos_cita (estado_evento, fecha_evento);`, el plan cambia de **`Seq Scan`** a **`Bitmap Index Scan` / `Index Scan`**, reduciendo el tiempo de ejecución en más de un orden de magnitud (valores exactos medidos en `evidencias/contenedor_p912.txt`).
4. **Consulta que NO aprovecha el índice:** `WHERE LOWER(codigo_evento) LIKE '%999%'` fuerza `Seq Scan` porque el comodín inicial `%` impide búsquedas por prefijo en un B-Tree y la columna `codigo_evento` ni siquiera forma parte del índice compuesto.
5. **Costo del índice:** El script reporta el tamaño exacto en disco (`pg_relation_size`) de `log_eventos_cita` vs `idx_log_eventos_estado_fecha`; cada `INSERT`/`UPDATE` masivo ahora debe actualizar también las hojas del B-Tree.
