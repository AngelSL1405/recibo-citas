-- =====================================================================
-- Práctica 4 - Ejercicio 1.7: 3 restricciones de dominio sobre una COPIA
-- del almacén de consumo de agua CDMX (data_warehouse)
-- =====================================================================

BEGIN;

CREATE TEMP TABLE fact_consumo_agua_copia (LIKE fact_consumo_agua INCLUDING ALL) ON COMMIT DROP;
INSERT INTO fact_consumo_agua_copia SELECT * FROM fact_consumo_agua;

\echo '=== Conteo en copia de fact_consumo_agua ==='
SELECT COUNT(*) AS filas_copia FROM fact_consumo_agua_copia;

-- Restricción 1: Consumo total no negativo
ALTER TABLE fact_consumo_agua_copia
    ADD CONSTRAINT ck_consumo_total_no_neg
    CHECK (consumo_total >= 0 AND consumo_total_dom >= 0 AND consumo_total_no_dom >= 0 AND consumo_total_mixto >= 0);

-- Restricción 2: Promedios no negativos
ALTER TABLE fact_consumo_agua_copia
    ADD CONSTRAINT ck_consumo_prom_no_neg
    CHECK (consumo_prom >= 0 AND consumo_prom_dom >= 0 AND consumo_prom_no_dom >= 0 AND consumo_prom_mixto >= 0);

-- Restricción 3: Coherencia aritmética (tolerancia de redondeo <= 0.05 m3)
ALTER TABLE fact_consumo_agua_copia
    ADD CONSTRAINT ck_consumo_suma_coherente
    CHECK (ABS(consumo_total - (consumo_total_dom + consumo_total_no_dom + consumo_total_mixto)) <= 0.05);

\echo '=== Las 3 restricciones de dominio se aplicaron sobre los 70,886 registros reales ==='
SELECT
    MIN(consumo_total) AS min_total,
    MAX(consumo_total) AS max_total,
    MAX(ABS(consumo_total - (consumo_total_dom + consumo_total_no_dom + consumo_total_mixto))) AS max_diff_suma
FROM fact_consumo_agua_copia;

ROLLBACK;
