-- =====================================================================
-- Práctica 5 - Ejercicio 2.4: DML avanzado y transacciones en recibo_citas
-- =====================================================================

\echo '=== 1a. INSERT ... SELECT (duplicar programación de una cita a nueva fecha) ==='
BEGIN;
INSERT INTO cita (
    id_proveedor, id_transportista, id_anden, id_programador,
    fecha_programada, hora_inicio, hora_fin, estado, prioridad
)
SELECT
    id_proveedor, id_transportista, id_anden, id_programador,
    DATE '2027-02-01', hora_inicio, hora_fin, 'PROGRAMADA'::estado_cita_enum, 'NORMAL'
FROM cita WHERE id_cita = 1
RETURNING id_cita, id_anden, fecha_programada, estado;

\echo '=== 1b. INSERT ... ON CONFLICT DO UPDATE (UPSERT de proveedor por RFC) ==='
INSERT INTO proveedor (rfc, nombre, correo, activo)
VALUES ('BBB010101A1D', 'Distribuidora Actualizada S.A.', 'nuevo.contacto@proveedor001.com.mx', TRUE)
ON CONFLICT (rfc) DO UPDATE
SET nombre = EXCLUDED.nombre, correo = EXCLUDED.correo
RETURNING id_proveedor, rfc, nombre, correo;

\echo '=== 2a. UPDATE ... FROM (desactivar proveedores sin citas completadas recientes) ==='
UPDATE cita c
SET prioridad = 'ALTA'
FROM proveedor p
WHERE c.id_proveedor = p.id_proveedor
  AND p.activo = TRUE
  AND c.estado = 'EN_ANDEN'
RETURNING c.id_cita, c.estado, c.prioridad;

\echo '=== 2b. UPDATE con CASE (clasificar prioridad según estado y fecha) ==='
UPDATE cita
SET prioridad = CASE
    WHEN estado = 'EN_ANDEN' THEN 'URGENTE'
    WHEN estado = 'PROGRAMADA' AND fecha_programada <= DATE '2026-06-30' THEN 'ALTA'
    WHEN estado = 'CANCELADA' THEN 'BAJA'
    ELSE 'NORMAL'
END;
SELECT prioridad, COUNT(*) FROM cita GROUP BY prioridad ORDER BY prioridad;

\echo '=== 3a. Borrado lógico vs 3b. DELETE con subconsulta ==='
-- Borrado lógico: conserva trazabilidad e historial de recepciones
UPDATE cita SET eliminado = TRUE WHERE estado = 'CANCELADA';
SELECT COUNT(*) AS citas_marcadas_eliminadas FROM cita WHERE eliminado = TRUE;

-- DELETE con subconsulta: solo sobre citas canceladas sin recepción asociada
DELETE FROM cita
WHERE id_cita IN (
    SELECT c.id_cita FROM cita c
    LEFT JOIN recepcion r ON r.id_cita = c.id_cita
    WHERE c.estado = 'CANCELADA' AND r.id_cita IS NULL
    LIMIT 5
);
SELECT COUNT(*) AS citas_restantes_tras_delete FROM cita;
ROLLBACK;

\echo '=== 4. Transacción multi-tabla con SAVEPOINT, ROLLBACK TO SAVEPOINT y COMMIT ==='
BEGIN;
INSERT INTO cita (
    id_proveedor, id_transportista, id_anden, id_programador,
    fecha_programada, hora_inicio, hora_fin, estado
) VALUES (1, 1, 1, 1, DATE '2027-03-15', TIME '10:00', TIME '11:30', 'PROGRAMADA')
RETURNING id_cita \gset nueva_

INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
VALUES (:nueva_id_cita, 1, 50.00);

SAVEPOINT sp_antes_segundo_material;

INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
VALUES (:nueva_id_cita, 2, 999.00);

-- El programador corrige y revierte solo el segundo material
ROLLBACK TO SAVEPOINT sp_antes_segundo_material;

INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
VALUES (:nueva_id_cita, 3, 25.00);

SELECT id_cita, id_material, cantidad_programada FROM cita_material WHERE id_cita = :nueva_id_cita;
ROLLBACK;

\echo '=== 5. Transacción que falla a la mitad y deja la base intacta ==='
SELECT COUNT(*) AS citas_antes_fallo FROM cita;
BEGIN;
INSERT INTO cita (
    id_proveedor, id_transportista, id_anden, id_programador,
    fecha_programada, hora_inicio, hora_fin, estado
) VALUES (1, 1, 2, 1, DATE '2027-04-10', TIME '08:00', TIME '09:00', 'PROGRAMADA');
-- Violación deliberada de dom_cantidad_pos
INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
VALUES (currval('cita_id_cita_seq'), 1, -15.00);
COMMIT;
SELECT COUNT(*) AS citas_despues_fallo FROM cita;
