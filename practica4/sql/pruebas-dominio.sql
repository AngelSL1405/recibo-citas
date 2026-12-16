-- =====================================================================
-- Práctica 4 - Ejercicio 1.5: 10 pruebas de restricciones de dominio
-- Ejecutar sobre la base poblada (practica45) SIN -v ON_ERROR_STOP=1
-- para observar cada mensaje de rechazo del gestor PostgreSQL 16.
-- =====================================================================

\echo '--- CASO 1: NOT NULL en proveedor.nombre ---'
INSERT INTO proveedor (rfc, nombre, correo) VALUES ('ZZZ010101AA1', NULL, 'ok@test.mx');

\echo '--- CASO 2: DEFAULT en proveedor.activo y cita.estado ---'
BEGIN;
INSERT INTO proveedor (rfc, nombre, correo) VALUES ('ZZZ010101AA2', 'Prueba Default', 'def@test.mx')
RETURNING rfc, activo;
ROLLBACK;

\echo '--- CASO 3: UNIQUE simple en proveedor.rfc (duplicado) ---'
INSERT INTO proveedor (rfc, nombre, correo)
SELECT rfc, 'Duplicado RFC', 'dup@test.mx' FROM proveedor LIMIT 1;

\echo '--- CASO 4: UNIQUE compuesta en cita (id_anden, fecha_programada, hora_inicio) ---'
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
SELECT id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin
FROM cita LIMIT 1;

\echo '--- CASO 5: CHECK de rango (dom_cantidad_pos) en cita_material ---'
INSERT INTO cita_material (id_cita, id_material, cantidad_programada) VALUES (1, 50, -10.00);

\echo '--- CASO 6: CHECK de formato (dom_correo) en usuario ---'
INSERT INTO usuario (nombre, correo, tipo) VALUES ('Usuario Sin Arroba', 'usuario-invalido.mx', 'P');

\echo '--- CASO 7: CHECK de formato (dom_rfc_mx) en proveedor ---'
INSERT INTO proveedor (rfc, nombre, correo) VALUES ('12345', 'RFC Invalido', 'rfc@test.mx');

\echo '--- CASO 8: ENUM unidad_medida_enum en material (valor fuera de lista) ---'
INSERT INTO material (sku, descripcion, unidad_medida, id_categoria)
VALUES ('MAT-9999', 'Unidad invalida', 'TONELADA', 1);

\echo '--- CASO 9: CHECK entre columnas en cita (hora_fin <= hora_inicio) ---'
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
VALUES (1, 1, 1, 1, DATE '2027-01-10', TIME '14:00', TIME '13:00');

\echo '--- CASO 10: CHECK entre columnas en recepcion (fin_descarga <= inicio_descarga) ---'
INSERT INTO recepcion (id_cita, id_operador, hora_llegada, inicio_descarga, fin_descarga)
VALUES (450, 121, '2026-06-10 09:00+00', '2026-06-10 09:30+00', '2026-06-10 09:15+00');
