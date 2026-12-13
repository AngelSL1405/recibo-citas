-- Mejora 2 (ver articulo.md): precalcular el agregado "colonia x bimestre".
-- Se ejecuta sobre el warehouse del proyecto asignado (contenedor data_warehouse_cdmx, base data_warehouse).
-- Desde PowerShell, en la carpeta de este repositorio:
--   Get-Content articulo\mejora2_vista_materializada.sql | docker exec -i data_warehouse_cdmx psql -U postgres -d data_warehouse
-- Anota las dos lineas "Execution Time" (antes y despues) y los dos conteos del paso 4.

\echo '=== 1. ANTES: la consulta recorre toda la tabla de hechos'
EXPLAIN (ANALYZE, BUFFERS)
SELECT u.alcaldia, u.colonia, t.bimestre, SUM(f.consumo_total) AS consumo_total
FROM fact_consumo_agua f
JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
GROUP BY u.alcaldia, u.colonia, t.bimestre;

\echo '=== 2. LA MEJORA: vista materializada con indice unico'
DROP MATERIALIZED VIEW IF EXISTS mv_consumo_colonia_bimestre;
CREATE MATERIALIZED VIEW mv_consumo_colonia_bimestre AS
SELECT f.id_ubicacion, t.bimestre, SUM(f.consumo_total) AS consumo_total
FROM fact_consumo_agua f
JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
GROUP BY f.id_ubicacion, t.bimestre;
CREATE UNIQUE INDEX ux_mv_consumo_colonia_bimestre
    ON mv_consumo_colonia_bimestre (id_ubicacion, bimestre);
ANALYZE mv_consumo_colonia_bimestre;

\echo '=== 3. DESPUES: la misma pregunta leyendo la vista'
EXPLAIN (ANALYZE, BUFFERS)
SELECT u.alcaldia, u.colonia, m.bimestre, m.consumo_total
FROM mv_consumo_colonia_bimestre m
JOIN dim_ubicacion u ON u.id_ubicacion = m.id_ubicacion;

\echo '=== 4. CORRECCION: las dos consultas deben dar el mismo resultado (0 y 0)'
SELECT COUNT(*) AS solo_en_original FROM (
    SELECT u.alcaldia, u.colonia, t.bimestre, SUM(f.consumo_total) AS consumo_total
    FROM fact_consumo_agua f
    JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
    JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
    GROUP BY u.alcaldia, u.colonia, t.bimestre
    EXCEPT
    SELECT u.alcaldia, u.colonia, m.bimestre, m.consumo_total
    FROM mv_consumo_colonia_bimestre m
    JOIN dim_ubicacion u ON u.id_ubicacion = m.id_ubicacion
) x;
SELECT COUNT(*) AS solo_en_vista FROM (
    SELECT u.alcaldia, u.colonia, m.bimestre, m.consumo_total
    FROM mv_consumo_colonia_bimestre m
    JOIN dim_ubicacion u ON u.id_ubicacion = m.id_ubicacion
    EXCEPT
    SELECT u.alcaldia, u.colonia, t.bimestre, SUM(f.consumo_total)
    FROM fact_consumo_agua f
    JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
    JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
    GROUP BY u.alcaldia, u.colonia, t.bimestre
) y;

-- Para dejar el warehouse exactamente como estaba, ejecuta despues:
--   DROP MATERIALIZED VIEW mv_consumo_colonia_bimestre;
