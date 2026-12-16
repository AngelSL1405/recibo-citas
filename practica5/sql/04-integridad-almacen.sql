-- =====================================================================
-- Práctica 5 - Ejercicio 2.5: Integridad referencial en data_warehouse
-- =====================================================================

\echo '=== 1. Claves foráneas declaradas actualmente en data_warehouse ==='
SELECT conname, conrelid::regclass AS tabla, confrelid::regclass AS referencia
FROM pg_constraint
WHERE contype = 'f'
ORDER BY tabla, conname;

\echo '=== 2. Búsqueda de hechos huérfanos en fact_consumo_agua (debe dar 0) ==='
SELECT
    (SELECT COUNT(*) FROM fact_consumo_agua f LEFT JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion WHERE u.id_ubicacion IS NULL) AS huerfanos_ubicacion,
    (SELECT COUNT(*) FROM fact_consumo_agua f LEFT JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo WHERE t.id_tiempo IS NULL) AS huerfanos_tiempo,
    (SELECT COUNT(*) FROM fact_consumo_agua f LEFT JOIN dim_indice_des d ON d.id_indice_des = f.id_indice_des WHERE d.id_indice_des IS NULL) AS huerfanos_indice;

\echo '=== 3. Validación explícita de FKs sobre copia temporal ==='
BEGIN;
CREATE TEMP TABLE fact_copia (LIKE fact_consumo_agua INCLUDING DEFAULTS) ON COMMIT DROP;
INSERT INTO fact_copia SELECT * FROM fact_consumo_agua;
ALTER TABLE fact_copia
    ADD CONSTRAINT fk_copia_ubicacion FOREIGN KEY (id_ubicacion) REFERENCES dim_ubicacion (id_ubicacion),
    ADD CONSTRAINT fk_copia_tiempo FOREIGN KEY (id_tiempo) REFERENCES dim_tiempo (id_tiempo),
    ADD CONSTRAINT fk_copia_indice FOREIGN KEY (id_indice_des) REFERENCES dim_indice_des (id_indice_des);
SELECT COUNT(*) AS filas_validadas_con_fk FROM fact_copia;
ROLLBACK;
