-- =====================================================================
-- Práctica 3 - Ejercicio 8: Cambio de esquema individual (Propuesta 1 - IA)
-- Autor: Angel Ignacio Saavedra Lopez (@AngelSL1405)
-- Issue de referencia: https://github.com/AngelSL1405/recibo-citas/issues/1
-- Base destino: data_warehouse (proyecto asignado Data_Warehouse_IJCOPI)
-- =====================================================================

-- 1. Catálogo de versiones del modelo de detección de anomalías
CREATE TABLE IF NOT EXISTS dim_modelo_deteccion (
    id_modelo SERIAL,
    nombre_modelo VARCHAR(80) NOT NULL,
    version_modelo VARCHAR(20) NOT NULL,
    descripcion TEXT NOT NULL,
    umbral_score NUMERIC(6,3) NOT NULL CHECK (umbral_score > 0),
    creado_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT pk_dim_modelo_deteccion PRIMARY KEY (id_modelo),
    CONSTRAINT uq_modelo_version UNIQUE (nombre_modelo, version_modelo)
);

-- 2. Tabla de hechos para persistir anomalías detectadas por el modelo
CREATE TABLE IF NOT EXISTS fact_anomalia_consumo (
    id_anomalia BIGSERIAL,
    id_modelo INTEGER NOT NULL,
    id_ubicacion INTEGER NOT NULL,
    bimestre SMALLINT NOT NULL CHECK (bimestre BETWEEN 1 AND 6),
    consumo_observado NUMERIC(14,2) NOT NULL CHECK (consumo_observado >= 0),
    mediana_alcaldia_log NUMERIC(10,6) NOT NULL,
    score_mg NUMERIC(8,4) NOT NULL CHECK (score_mg >= 0),
    tipo_anomalia VARCHAR(10) NOT NULL CHECK (tipo_anomalia IN ('EXCESO', 'DEFICIT')),
    detectada_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT pk_fact_anomalia_consumo PRIMARY KEY (id_anomalia),
    CONSTRAINT uq_anomalia_modelo_ubic_bim UNIQUE (id_modelo, id_ubicacion, bimestre),
    CONSTRAINT fk_anomalia_modelo FOREIGN KEY (id_modelo)
        REFERENCES dim_modelo_deteccion (id_modelo) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_anomalia_ubicacion FOREIGN KEY (id_ubicacion)
        REFERENCES dim_ubicacion (id_ubicacion) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_anomalia_score ON fact_anomalia_consumo (tipo_anomalia, score_mg DESC);

-- 3. Registrar versión 1.0 del detector robusto M_g (mediana + MAD en escala log1p)
INSERT INTO dim_modelo_deteccion (nombre_modelo, version_modelo, descripcion, umbral_score)
VALUES (
    'Mg-Log-MAD',
    'v1.0',
    'Puntaje z modificado 0.6745 * |log1p(x) - mediana| / MAD por alcaldia y bimestre',
    3.500
)
ON CONFLICT (nombre_modelo, version_modelo) DO NOTHING;

-- 4. Poblar anomalías reales directamente desde fact_consumo_agua
WITH consumo_colonia AS (
    SELECT
        u.id_ubicacion,
        u.alcaldia,
        t.bimestre,
        SUM(f.consumo_total) AS consumo_obs,
        LN(1 + SUM(f.consumo_total)) AS log_x
    FROM fact_consumo_agua f
    JOIN dim_ubicacion u ON f.id_ubicacion = u.id_ubicacion
    JOIN dim_tiempo t ON f.id_tiempo = t.id_tiempo
    GROUP BY u.id_ubicacion, u.alcaldia, t.bimestre
),
medianas AS (
    SELECT
        alcaldia,
        bimestre,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY log_x) AS med_log
    FROM consumo_colonia
    GROUP BY alcaldia, bimestre
),
mads AS (
    SELECT
        c.alcaldia,
        c.bimestre,
        m.med_log,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ABS(c.log_x - m.med_log)) AS mad_log
    FROM consumo_colonia c
    JOIN medianas m ON c.alcaldia = m.alcaldia AND c.bimestre = m.bimestre
    GROUP BY c.alcaldia, c.bimestre, m.med_log
),
puntajes AS (
    SELECT
        c.id_ubicacion,
        c.bimestre,
        c.consumo_obs,
        d.med_log,
        (0.6745 * ABS(c.log_x - d.med_log) / NULLIF(d.mad_log, 0)) AS score_mg,
        CASE WHEN c.log_x >= d.med_log THEN 'EXCESO' ELSE 'DEFICIT' END AS tipo_anomalia
    FROM consumo_colonia c
    JOIN mads d ON c.alcaldia = d.alcaldia AND c.bimestre = d.bimestre
)
INSERT INTO fact_anomalia_consumo (
    id_modelo, id_ubicacion, bimestre, consumo_observado, mediana_alcaldia_log, score_mg, tipo_anomalia
)
SELECT
    (SELECT id_modelo FROM dim_modelo_deteccion WHERE nombre_modelo = 'Mg-Log-MAD' AND version_modelo = 'v1.0'),
    p.id_ubicacion,
    p.bimestre,
    ROUND(p.consumo_obs::NUMERIC, 2),
    ROUND(p.med_log::NUMERIC, 6),
    ROUND(p.score_mg::NUMERIC, 4),
    p.tipo_anomalia
FROM puntajes p
WHERE p.score_mg >= 3.5
ON CONFLICT (id_modelo, id_ubicacion, bimestre) DO NOTHING;

-- 5. Consulta solo posible después del cambio: top 10 anomalías detectadas (EXCESO y DEFICIT) con versión de modelo
SELECT
    m.nombre_modelo || ' ' || m.version_modelo AS modelo,
    u.alcaldia,
    u.colonia,
    a.bimestre,
    a.tipo_anomalia,
    a.consumo_observado,
    a.score_mg,
    a.detectada_en::DATE AS fecha
FROM fact_anomalia_consumo a
JOIN dim_modelo_deteccion m ON a.id_modelo = m.id_modelo
JOIN dim_ubicacion u ON a.id_ubicacion = u.id_ubicacion
ORDER BY a.score_mg DESC
LIMIT 10;
