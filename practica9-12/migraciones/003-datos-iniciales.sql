-- =====================================================================
-- Prácticas 6-8 - Migración 003: Carga determinista e idempotente
-- =====================================================================
BEGIN;

INSERT INTO proveedor (rfc, nombre, correo, activo) VALUES
('EMP010101A1A', 'Empaques del Centro S.A.', 'ventas@empaquescentro.mx', TRUE),
('ACE020202B2B', 'Aceros Industriales MX', 'logistica@acerosmx.com', TRUE),
('QUI030303C3C', 'Quimicos del Valle S.A.', 'envios@quimicosvalle.mx', TRUE),
('ELE040404D4D', 'Componentes Electro Norte', 'citas@electronorte.mx', TRUE),
('LUB050505E5E', 'Lubricantes Bajio S.A.', 'recibo@lubbajio.mx', TRUE),
('TOR060606F6F', 'Tornilleria Nacional', 'entregas@tornac.mx', TRUE),
('PLA070707G7G', 'Plasticos Tecnicos CDMX', 'contacto@plastec.mx', TRUE),
('REF080808H8H', 'Refacciones Omega S.A.', 'almacen@refomega.mx', FALSE),
('SEG090909J9J', 'Seguridad Industrial Pro', 'pedidos@segpro.mx', TRUE),
('LIM101010K0K', 'Insumos Limpios del Sur', 'citas@limpsur.mx', TRUE)
ON CONFLICT (rfc) DO NOTHING;

INSERT INTO transportista (nombre, telefono)
SELECT v.nombre, v.telefono FROM (VALUES
('Transportes Azteca', '5511000001'),
('Fletes del Norte', '5511000002'),
('Logistica Express MX', '5511000003'),
('Carga Segura Bajio', '5511000004'),
('Autotransportes Metro', '5511000005'),
('Envios Rapidos CDMX', '5511000006'),
('Red Vial Industrial', '5511000007'),
('Linea Terrestre Sur', '5511000008')
) AS v(nombre, telefono)
WHERE NOT EXISTS (SELECT 1 FROM transportista t WHERE t.nombre = v.nombre);

INSERT INTO anden (codigo, activo) VALUES
('AND-01', TRUE), ('AND-02', TRUE), ('AND-03', TRUE), ('AND-04', TRUE),
('AND-05', TRUE), ('AND-06', FALSE)
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO categoria_material (nombre) VALUES
('Empaque'), ('Acero'), ('Quimicos'), ('Electronica'), ('Lubricantes'), ('Seguridad')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO material (sku, descripcion, unidad_medida, id_categoria) VALUES
('EMP-001', 'Caja carton corrugado 40x40', 'CAJA', 1),
('EMP-002', 'Rollo playo industrial 18in', 'PZA', 1),
('EMP-003', 'Tarima madera estandar', 'PZA', 1),
('ACE-001', 'Perfil PTR 2x2 cal 14', 'PZA', 2),
('ACE-002', 'Lamina galvanizada 4x8', 'KG', 2),
('QUI-001', 'Solvente dielectrico 20L', 'LT', 3),
('ELE-001', 'Sensor inductivo 24V', 'PZA', 4),
('LUB-001', 'Aceite hidraulico ISO 68', 'LT', 5),
('SEG-001', 'Guante anticorte nivel 5', 'PZA', 6),
('SEG-002', 'Casco dielectrico clase E', 'PZA', 6)
ON CONFLICT (sku) DO NOTHING;

INSERT INTO usuario (nombre, correo, tipo) VALUES
('Ana Programadora', 'ana.prog@recibocitas.mx', 'P'),
('Luis Programador', 'luis.prog@recibocitas.mx', 'P'),
('Sofia Programadora', 'sofia.prog@recibocitas.mx', 'P'),
('Carlos Operador', 'carlos.oper@recibocitas.mx', 'O'),
('Diego Operador', 'diego.oper@recibocitas.mx', 'O'),
('Elena Operadora', 'elena.oper@recibocitas.mx', 'O'),
('Marco Operador', 'marco.oper@recibocitas.mx', 'O')
ON CONFLICT (correo) DO NOTHING;

INSERT INTO programador_cita (id_usuario, tipo, turno, ext_tel) VALUES
(1, 'P', 'MATUTINO', '1001'),
(2, 'P', 'VESPERTINO', '1002'),
(3, 'P', 'MATUTINO', '1003')
ON CONFLICT (id_usuario) DO NOTHING;

INSERT INTO operador_anden (id_usuario, tipo, id_anden_base, cert_montacargas) VALUES
(4, 'O', 1, TRUE),
(5, 'O', 2, TRUE),
(6, 'O', 3, FALSE),
(7, 'O', NULL, TRUE)
ON CONFLICT (id_usuario) DO NOTHING;

-- 14 citas: proveedor 1 cubre TODOS los materiales de la categoria 1 (Empaque: 1, 2, 3) -> ideal para Division!
INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin, estado, prioridad) VALUES
(1, 1, 1, 1, '2026-11-01', '08:00', '09:30', 'COMPLETADA', 'ALTA'),
(1, 2, 2, 1, '2026-11-02', '09:00', '10:30', 'COMPLETADA', 'NORMAL'),
(2, 3, 1, 2, '2026-11-03', '10:00', '11:30', 'COMPLETADA', 'ALTA'),
(3, 4, 3, 2, '2026-11-04', '08:00', '09:30', 'COMPLETADA', 'NORMAL'),
(4, 5, 4, 3, '2026-11-05', '11:00', '12:30', 'COMPLETADA', 'URGENTE'),
(5, 6, 2, 1, '2026-11-06', '08:00', '09:30', 'COMPLETADA', 'NORMAL'),
(6, 7, 5, 2, '2026-11-07', '13:00', '14:30', 'PROGRAMADA', 'ALTA'),
(7, 8, 1, 3, '2026-11-08', '08:00', '09:30', 'EN_ANDEN', 'URGENTE'),
(2, 1, 3, 1, '2026-11-09', '10:00', '11:30', 'PROGRAMADA', 'NORMAL'),
(9, 2, 4, 2, '2026-11-10', '09:00', '10:30', 'CANCELADA', 'BAJA'),
(10, 3, 2, 3, '2026-11-11', '14:00', '15:30', 'COMPLETADA', 'NORMAL'),
(1, 4, 5, 1, '2026-11-12', '08:00', '09:30', 'COMPLETADA', 'ALTA'),
(3, 5, 1, 2, '2026-11-13', '12:00', '13:30', 'EN_ANDEN', 'URGENTE'),
(5, 6, 3, 3, '2026-11-14', '15:00', '16:30', 'PROGRAMADA', 'NORMAL')
ON CONFLICT (id_anden, fecha_programada, hora_inicio) DO NOTHING;

INSERT INTO cita_material (id_cita, id_material, cantidad_programada) VALUES
(1, 1, 100.00), (1, 2, 50.00),
(2, 3, 40.00),
(3, 4, 80.00), (3, 5, 200.00),
(4, 6, 60.00),
(5, 7, 150.00),
(6, 8, 90.00),
(7, 4, 30.00),
(8, 1, 75.00),
(9, 5, 120.00),
(10, 9, 45.00),
(11, 10, 60.00),
(12, 1, 110.00), (12, 3, 35.00),
(13, 6, 40.00),
(14, 8, 70.00)
ON CONFLICT (id_cita, id_material) DO NOTHING;

INSERT INTO recepcion (id_cita, id_operador, hora_llegada, inicio_descarga, fin_descarga) VALUES
(1, 4, '2026-11-01 08:02+00', '2026-11-01 08:10+00', '2026-11-01 09:05+00'),
(2, 5, '2026-11-02 09:05+00', '2026-11-02 09:15+00', '2026-11-02 10:10+00'),
(3, 4, '2026-11-03 10:00+00', '2026-11-03 10:12+00', '2026-11-03 11:20+00'),
(4, 6, '2026-11-04 08:04+00', '2026-11-04 08:14+00', '2026-11-04 09:00+00'),
(5, 5, '2026-11-05 11:01+00', '2026-11-05 11:10+00', '2026-11-05 12:05+00'),
(6, 7, '2026-11-06 08:03+00', '2026-11-06 08:11+00', '2026-11-06 09:00+00'),
(11, 6, '2026-11-11 14:05+00', '2026-11-11 14:15+00', '2026-11-11 15:10+00'),
(12, 4, '2026-11-12 08:00+00', '2026-11-12 08:08+00', '2026-11-12 09:12+00')
ON CONFLICT (id_cita) DO NOTHING;

INSERT INTO recepcion_material (id_cita, id_material, cantidad_recibida, cantidad_rechazada) VALUES
(1, 1, 95.00, 5.00), (1, 2, 50.00, 0.00),
(2, 3, 40.00, 0.00),
(3, 4, 78.00, 2.00), (3, 5, 200.00, 0.00),
(4, 6, 60.00, 0.00),
(5, 7, 145.00, 5.00),
(6, 8, 90.00, 0.00),
(11, 10, 60.00, 0.00),
(12, 1, 110.00, 0.00), (12, 3, 34.00, 1.00)
ON CONFLICT (id_cita, id_material) DO NOTHING;

COMMIT;
