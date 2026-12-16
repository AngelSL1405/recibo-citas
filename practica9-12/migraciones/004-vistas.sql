-- =====================================================================
-- Práctica 9-12 - Migración 004: Tres vistas (reporte, seguridad, actualizable)
-- =====================================================================
BEGIN;

-- 1. Vista de reporte (oculta reunión de 5 tablas)
CREATE OR REPLACE VIEW v_reporte_citas_detalle AS
SELECT
    c.id_cita,
    c.fecha_programada,
    c.estado,
    c.prioridad,
    p.nombre AS proveedor,
    a.codigo AS anden,
    m.sku,
    cm.cantidad_programada
FROM cita c
JOIN proveedor p ON p.id_proveedor = c.id_proveedor
JOIN anden a ON a.id_anden = c.id_anden
JOIN cita_material cm ON cm.id_cita = c.id_cita
JOIN material m ON m.id_material = cm.id_material;

-- 2. Vista de seguridad (omite columnas sensibles: rfc y correo)
CREATE OR REPLACE VIEW v_proveedores_publico AS
SELECT id_proveedor, nombre, activo
FROM proveedor;

-- 3. Vista actualizable (una sola tabla, sin agregaciones, WITH LOCAL CHECK OPTION)
CREATE OR REPLACE VIEW v_andenes_activos AS
SELECT id_anden, codigo, activo
FROM anden
WHERE activo = TRUE
WITH LOCAL CHECK OPTION;

-- Rol de consulta restringido que solo puede leer la vista de seguridad y NO la tabla proveedor
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta_p9') THEN
        CREATE ROLE rol_consulta_p9 NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rol_consulta_p9;
REVOKE ALL ON proveedor FROM rol_consulta_p9;
GRANT SELECT ON v_proveedores_publico TO rol_consulta_p9;

COMMIT;
