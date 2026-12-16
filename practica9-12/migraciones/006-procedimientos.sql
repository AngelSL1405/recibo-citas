-- =====================================================================
-- Práctica 12 - Migración 006: Dos procedimientos almacenados y permisos
-- =====================================================================
BEGIN;

-- Procedimiento 1: Alta atómica multi-tabla (cita + cita_material) con validaciones
CREATE OR REPLACE PROCEDURE sp_registrar_cita_con_material(
    p_id_proveedor INTEGER,
    p_id_transportista INTEGER,
    p_id_anden INTEGER,
    p_id_programador INTEGER,
    p_fecha DATE,
    p_hora_ini TIME,
    p_hora_fin TIME,
    p_id_material INTEGER,
    p_cantidad NUMERIC(12,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_anden_activo BOOLEAN;
    v_id_cita INTEGER;
BEGIN
    IF p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad programada debe ser mayor a cero (recibido: %).', p_cantidad;
    END IF;

    SELECT activo INTO v_anden_activo FROM anden WHERE id_anden = p_id_anden;
    IF v_anden_activo IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'El andén % está inactivo o no existe.', p_id_anden;
    END IF;

    INSERT INTO cita (
        id_proveedor, id_transportista, id_anden, id_programador,
        fecha_programada, hora_inicio, hora_fin, estado, prioridad
    ) VALUES (
        p_id_proveedor, p_id_transportista, p_id_anden, p_id_programador,
        p_fecha, p_hora_ini, p_hora_fin, 'PROGRAMADA', 'NORMAL'
    ) RETURNING id_cita INTO v_id_cita;

    INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
    VALUES (v_id_cita, p_id_material, p_cantidad);
END;
$$;

-- Procedimiento 2: Cambio controlado de estado con SECURITY DEFINER (Ej 4.4)
CREATE OR REPLACE PROCEDURE sp_cambiar_estado_cita(
    p_id_cita INTEGER,
    p_nuevo_estado estado_cita_enum
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_actual estado_cita_enum;
BEGIN
    SELECT estado INTO v_actual FROM cita WHERE id_cita = p_id_cita;
    IF v_actual IS NULL THEN
        RAISE EXCEPTION 'La cita % no existe.', p_id_cita;
    END IF;
    IF v_actual = 'CANCELADA' THEN
        RAISE EXCEPTION 'No se puede reactivar una cita CANCELADA (id_cita=%).', p_id_cita;
    END IF;

    UPDATE cita SET estado = p_nuevo_estado WHERE id_cita = p_id_cita;
END;
$$;

-- Rol de aplicación para Ejercicio 4.4: sin UPDATE directo en cita, solo EXECUTE al SP
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_app_p12') THEN
        CREATE ROLE rol_app_p12 NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rol_app_p12;
GRANT SELECT ON cita, auditoria_citas TO rol_app_p12;
REVOKE INSERT, UPDATE, DELETE ON cita FROM rol_app_p12;
GRANT EXECUTE ON PROCEDURE sp_cambiar_estado_cita(INTEGER, estado_cita_enum) TO rol_app_p12;

COMMIT;
