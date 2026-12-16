-- =====================================================================
-- Práctica 3 - Ejercicio 6.2: Pruebas de rechazo de restricciones
-- =====================================================================

-- Datos mínimos válidos para ejecutar las pruebas
INSERT INTO proveedor (rfc, nombre, correo) VALUES ('ANA010203AB1', 'Distribuidora Anahuac', 'contacto@anahuac.mx');
INSERT INTO transportista (nombre, telefono) VALUES ('Fletes del Valle', '5512345678');
INSERT INTO anden (codigo) VALUES ('A-04');
INSERT INTO categoria_material (nombre) VALUES ('Empaques');
INSERT INTO material (sku, descripcion, unidad_medida, id_categoria) VALUES ('EMP-004', 'Caja corrugada', 'PZA', 1);
INSERT INTO usuario (nombre, correo, tipo) VALUES ('Laura Mendez', 'laura@centro.mx', 'P');
INSERT INTO programador_cita (id_usuario, tipo, turno, ext_tel) VALUES (1, 'P', 'MATUTINO', '201');
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
VALUES (1, 1, 1, 1, '2026-12-14', '09:00', '10:00');

-- PRUEBA 1 (CHECK horario): hora_fin <= hora_inicio -> DEBE FALLAR (ck_cita_horario)
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
VALUES (1, 1, 1, 1, '2026-12-14', '11:00', '10:00');

-- PRUEBA 2 (CHECK cantidad positiva): cantidad_programada <= 0 -> DEBE FALLAR (ck_cita_material_cant)
INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
VALUES (1, 1, -5.00);

-- PRUEBA 3 (Especialización disjunta FK compuesta): insertar usuario tipo 'P' como operador 'O' -> DEBE FALLAR (fk_operador_usuario)
INSERT INTO operador_anden (id_usuario, tipo, id_anden_base, cert_montacargas)
VALUES (1, 'O', 1, TRUE);

-- PRUEBA 4 (UNIQUE horario por andén): misma fecha, andén y hora_inicio -> DEBE FALLAR (uq_cita_anden_horario)
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
VALUES (1, 1, 1, 1, '2026-12-14', '09:00', '10:30');
