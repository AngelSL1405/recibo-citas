-- =====================================================================
-- Práctica 12 - Migración 005: Tres disparadores en recibo_citas
--   1) BEFORE: validar que el proveedor esté activo (regla entre tablas)
--   2) AFTER : auditoría automática de cambios en cita
--   3) AFTER : mantener columna derivada cita.total_unidades_programadas
-- =====================================================================
BEGIN;

-- Columna derivada en cita (inicializada con conteo real)
ALTER TABLE cita
    ADD COLUMN IF NOT EXISTS total_unidades_programadas NUMERIC(14,2) NOT NULL DEFAULT 0;

UPDATE cita c
SET total_unidades_programadas = COALESCE((
    SELECT SUM(cm.cantidad_programada) FROM cita_material cm WHERE cm.id_cita = c.id_cita
), 0);

-- Tabla de auditoría
CREATE TABLE IF NOT EXISTS auditoria_citas (
    id_auditoria SERIAL PRIMARY KEY,
    operacion VARCHAR(10) NOT NULL,
    id_cita INTEGER NOT NULL,
    usuario_bd TEXT NOT NULL DEFAULT current_user,
    fecha_hora TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    estado_anterior TEXT,
    estado_nuevo TEXT
);

-- 1. BEFORE INSERT OR UPDATE ON cita: impedir agendar citas a proveedores inactivos
CREATE OR REPLACE FUNCTION fn_validar_proveedor_activo()
RETURNS TRIGGER AS $$
DECLARE
    v_activo BOOLEAN;
BEGIN
    SELECT activo INTO v_activo FROM proveedor WHERE id_proveedor = NEW.id_proveedor;
    IF v_activo IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'Regla de negocio violada: el proveedor % está inactivo y no puede recibir nuevas citas.', NEW.id_proveedor;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_cita_validar_proveedor_activo ON cita;
CREATE TRIGGER trg_cita_validar_proveedor_activo
BEFORE INSERT OR UPDATE OF id_proveedor ON cita
FOR EACH ROW EXECUTE FUNCTION fn_validar_proveedor_activo();

-- 2. AFTER INSERT OR UPDATE OR DELETE ON cita: auditoría
CREATE OR REPLACE FUNCTION fn_auditar_cita()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria_citas (operacion, id_cita, estado_anterior, estado_nuevo)
        VALUES ('INSERT', NEW.id_cita, NULL, NEW.estado::text);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO auditoria_citas (operacion, id_cita, estado_anterior, estado_nuevo)
        VALUES ('UPDATE', NEW.id_cita, OLD.estado::text, NEW.estado::text);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria_citas (operacion, id_cita, estado_anterior, estado_nuevo)
        VALUES ('DELETE', OLD.id_cita, OLD.estado::text, NULL);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_cita_auditoria ON cita;
CREATE TRIGGER trg_cita_auditoria
AFTER INSERT OR UPDATE OR DELETE ON cita
FOR EACH ROW EXECUTE FUNCTION fn_auditar_cita();

-- 3. AFTER INSERT OR UPDATE OR DELETE ON cita_material: mantener dato derivado
CREATE OR REPLACE FUNCTION fn_actualizar_total_unidades()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE cita
        SET total_unidades_programadas = total_unidades_programadas + NEW.cantidad_programada
        WHERE id_cita = NEW.id_cita;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE cita
        SET total_unidades_programadas = total_unidades_programadas - OLD.cantidad_programada
        WHERE id_cita = OLD.id_cita;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' THEN
        UPDATE cita
        SET total_unidades_programadas = total_unidades_programadas - OLD.cantidad_programada + NEW.cantidad_programada
        WHERE id_cita = NEW.id_cita;
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_cita_mantener_total_unidades ON cita_material;
CREATE TRIGGER trg_cita_mantener_total_unidades
AFTER INSERT OR UPDATE OR DELETE ON cita_material
FOR EACH ROW EXECUTE FUNCTION fn_actualizar_total_unidades();

COMMIT;
