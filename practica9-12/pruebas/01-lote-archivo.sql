-- =====================================================================
-- Práctica 9-12 - Ejercicio 2.4: Edición en lote (archivar citas CANCELADA)
-- Combina INSERT..SELECT, UPDATE y DELETE con subconsulta en una transacción.
-- =====================================================================
BEGIN;

CREATE TABLE IF NOT EXISTS cita_historico (
    id_cita INTEGER PRIMARY KEY,
    id_proveedor INTEGER NOT NULL,
    fecha_programada DATE NOT NULL,
    estado_final TEXT NOT NULL,
    archivada_en TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

\echo '=== Conteos ANTES del archivado ==='
SELECT
    (SELECT COUNT(*) FROM cita) AS citas_activas,
    (SELECT COUNT(*) FROM cita WHERE estado = 'CANCELADA') AS canceladas,
    (SELECT COUNT(*) FROM cita_historico) AS historico;

-- 1. INSERT desde consulta
INSERT INTO cita_historico (id_cita, id_proveedor, fecha_programada, estado_final)
SELECT id_cita, id_proveedor, fecha_programada, estado::text
FROM cita
WHERE estado = 'CANCELADA'
ON CONFLICT (id_cita) DO NOTHING;

-- 2. UPDATE previo para marcar eliminado = TRUE en auditoría
UPDATE cita SET eliminado = TRUE WHERE estado = 'CANCELADA';

-- 3. DELETE con subconsulta solo sobre filas ya confirmadas en cita_historico
DELETE FROM cita
WHERE id_cita IN (SELECT id_cita FROM cita_historico);

\echo '=== Conteos DESPUÉS del archivado (suma exacta, 0 pérdidas ni duplicados) ==='
SELECT
    (SELECT COUNT(*) FROM cita) AS citas_activas,
    (SELECT COUNT(*) FROM cita_historico) AS historico,
    (SELECT COUNT(*) FROM cita) + (SELECT COUNT(*) FROM cita_historico) AS suma_total;

ROLLBACK;
