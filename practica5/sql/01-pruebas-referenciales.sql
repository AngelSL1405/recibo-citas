-- =====================================================================
-- Práctica 5 - Ejercicio 2.3: Pruebas de integridad referencial
-- =====================================================================

\echo '=== 1. PRUEBA ON DELETE CASCADE (cita -> cita_material, recepcion, recepcion_material) ==='
BEGIN;
SELECT
    (SELECT COUNT(*) FROM cita WHERE id_cita = 1) AS citas_antes,
    (SELECT COUNT(*) FROM cita_material WHERE id_cita = 1) AS cita_mat_antes,
    (SELECT COUNT(*) FROM recepcion WHERE id_cita = 1) AS rec_antes,
    (SELECT COUNT(*) FROM recepcion_material WHERE id_cita = 1) AS rec_mat_antes;
DELETE FROM cita WHERE id_cita = 1;
SELECT
    (SELECT COUNT(*) FROM cita WHERE id_cita = 1) AS citas_despues,
    (SELECT COUNT(*) FROM cita_material WHERE id_cita = 1) AS cita_mat_despues,
    (SELECT COUNT(*) FROM recepcion WHERE id_cita = 1) AS rec_despues,
    (SELECT COUNT(*) FROM recepcion_material WHERE id_cita = 1) AS rec_mat_despues;
ROLLBACK;

\echo '=== 2. PRUEBA ON DELETE RESTRICT (proveedor con citas) ==='
DELETE FROM proveedor WHERE id_proveedor = 1;

\echo '=== 3. PRUEBA ON DELETE SET NULL (anden -> operador_anden.id_anden_base) ==='
BEGIN;
INSERT INTO anden (codigo, activo) VALUES ('AND-99', TRUE);
INSERT INTO usuario (nombre, correo, tipo) VALUES ('Operador Temp', 'op.temp@recibocitas.mx', 'O');
INSERT INTO operador_anden (id_usuario, tipo, id_anden_base, cert_montacargas)
VALUES (
    (SELECT id_usuario FROM usuario WHERE correo = 'op.temp@recibocitas.mx'),
    'O',
    (SELECT id_anden FROM anden WHERE codigo = 'AND-99'),
    TRUE
);
SELECT id_usuario, id_anden_base AS anden_antes FROM operador_anden
WHERE id_usuario = (SELECT id_usuario FROM usuario WHERE correo = 'op.temp@recibocitas.mx');
DELETE FROM anden WHERE codigo = 'AND-99';
SELECT id_usuario, id_anden_base AS anden_despues FROM operador_anden
WHERE id_usuario = (SELECT id_usuario FROM usuario WHERE correo = 'op.temp@recibocitas.mx');
ROLLBACK;

\echo '=== 4. PRUEBA ON UPDATE CASCADE (categoria_material -> material) ==='
BEGIN;
SELECT COUNT(*) AS mat_cat1_antes FROM material WHERE id_categoria = 1;
UPDATE categoria_material SET id_categoria = 999 WHERE id_categoria = 1;
SELECT COUNT(*) AS mat_cat999_despues FROM material WHERE id_categoria = 999;
ROLLBACK;

\echo '=== 5. INSERT CON CLAVE FORÁNEA INEXISTENTE ==='
INSERT INTO material (sku, descripcion, unidad_medida, id_categoria)
VALUES ('MAT-FAIL', 'Categoria inexistente', 'PZA', 99999);

\echo '=== 6. ORDEN DE CARGA: HIJA ANTES QUE PADRE ==='
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
VALUES (99999, 99999, 99999, 99999, DATE '2026-12-20', TIME '08:00', TIME '09:00');
