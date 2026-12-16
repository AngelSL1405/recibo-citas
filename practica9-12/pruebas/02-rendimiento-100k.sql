-- =====================================================================
-- Práctica 9-12 - Ejercicio 3.3: Rendimiento con 100,000 renglones
-- =====================================================================
DROP TABLE IF EXISTS log_eventos_cita;
CREATE TABLE log_eventos_cita (
    id_evento BIGSERIAL PRIMARY KEY,
    id_cita INTEGER NOT NULL,
    codigo_evento VARCHAR(20) NOT NULL,
    estado_evento VARCHAR(15) NOT NULL,
    fecha_evento DATE NOT NULL
);

INSERT INTO log_eventos_cita (id_cita, codigo_evento, estado_evento, fecha_evento)
SELECT
    (g % 14) + 1,
    'EVT-' || lpad(g::text, 6, '0'),
    CASE (g % 4)
        WHEN 0 THEN 'PROGRAMADA'
        WHEN 1 THEN 'EN_ANDEN'
        WHEN 2 THEN 'COMPLETADA'
        ELSE 'CANCELADA'
    END,
    DATE '2025-01-01' + (g % 730)
FROM generate_series(1, 100000) AS g;

ANALYZE log_eventos_cita;

\echo '=== 1. EXPLAIN ANALYZE ANTES DEL ÍNDICE (esperado: Seq Scan) ==='
EXPLAIN ANALYZE
SELECT id_evento, id_cita, codigo_evento
FROM log_eventos_cita
WHERE estado_evento = 'CANCELADA' AND fecha_evento = DATE '2026-06-15';

\echo '=== 2. Creando índice compuesto + ANALYZE ==='
CREATE INDEX idx_log_eventos_estado_fecha ON log_eventos_cita (estado_evento, fecha_evento);
ANALYZE log_eventos_cita;

\echo '=== 3. EXPLAIN ANALYZE DESPUÉS DEL ÍNDICE (esperado: Bitmap Index Scan / Index Scan) ==='
EXPLAIN ANALYZE
SELECT id_evento, id_cita, codigo_evento
FROM log_eventos_cita
WHERE estado_evento = 'CANCELADA' AND fecha_evento = DATE '2026-06-15';

\echo '=== 4. Consulta que NO aprovecha el índice (comodín inicial + función) ==='
EXPLAIN ANALYZE
SELECT COUNT(*) FROM log_eventos_cita WHERE LOWER(codigo_evento) LIKE '%999%';

\echo '=== 5. Costo en espacio del índice vs tabla ==='
SELECT
    pg_size_pretty(pg_relation_size('log_eventos_cita')) AS tamano_tabla,
    pg_size_pretty(pg_relation_size('idx_log_eventos_estado_fecha')) AS tamano_indice;
