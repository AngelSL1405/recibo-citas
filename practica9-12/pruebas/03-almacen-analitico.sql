-- =====================================================================
-- Práctica 9-12 - Ejercicio 3.4: 3 consultas analíticas en data_warehouse
-- =====================================================================

\echo '=== Q1: Ranking de alcaldías por consumo total (RANK OVER) ==='
SELECT
    u.alcaldia,
    ROUND(SUM(f.consumo_total)::numeric, 2) AS consumo_total_m3,
    RANK() OVER (ORDER BY SUM(f.consumo_total) DESC) AS ranking_cdmx
FROM fact_consumo_agua f
JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
GROUP BY u.alcaldia
ORDER BY ranking_cdmx
LIMIT 10;

\echo '=== Q2: Acumulado bimestral por alcaldía (SUM OVER PARTITION) ==='
SELECT
    u.alcaldia,
    t.bimestre,
    ROUND(SUM(f.consumo_total)::numeric, 2) AS consumo_bimestre,
    ROUND(SUM(SUM(f.consumo_total)) OVER (PARTITION BY u.alcaldia ORDER BY t.bimestre)::numeric, 2) AS acumulado_alcaldia
FROM fact_consumo_agua f
JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
GROUP BY u.alcaldia, t.bimestre
ORDER BY u.alcaldia, t.bimestre
LIMIT 12;

\echo '=== Q3: Desviación de cada colonia respecto al promedio de su alcaldía (AVG OVER) ==='
WITH col_agg AS (
    SELECT u.alcaldia, u.colonia, SUM(f.consumo_total) AS total_col
    FROM fact_consumo_agua f
    JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
    GROUP BY u.alcaldia, u.colonia
)
SELECT
    alcaldia,
    colonia,
    ROUND(total_col::numeric, 2) AS total_colonia,
    ROUND(AVG(total_col) OVER (PARTITION BY alcaldia)::numeric, 2) AS prom_alcaldia
FROM col_agg
ORDER BY total_col DESC
LIMIT 10;
