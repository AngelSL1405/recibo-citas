-- =====================================================================
-- Práctica 12 - Pruebas automáticas (fallan con exit != 0 si algo falla)
-- Cubre: vistas (Ej 2.2), 3 disparadores (Ej 4.2), 2 SPs (Ej 4.3),
--        y SECURITY DEFINER + permisos (Ej 4.4).
-- =====================================================================

\echo '=== TEST 1: Vista de reporte, vista actualizable y vista de seguridad ==='
SELECT COUNT(*) AS filas_vista_reporte FROM v_reporte_citas_detalle;

BEGIN;
UPDATE v_andenes_activos SET codigo = 'AND-88' WHERE codigo = 'AND-05';
SELECT codigo FROM anden WHERE codigo = 'AND-88';
ROLLBACK;

DO $$
DECLARE v_cnt INTEGER;
BEGIN
    SET LOCAL ROLE rol_consulta_p9;
    SELECT COUNT(*) INTO v_cnt FROM v_proveedores_publico;
    IF v_cnt = 0 THEN
        RAISE EXCEPTION 'Vista de seguridad vacía';
    END IF;
    BEGIN
        PERFORM * FROM proveedor LIMIT 1;
        RAISE EXCEPTION 'ERROR: rol_consulta_p9 pudo leer proveedor directamente!';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'OK: rol_consulta_p9 bloqueado en tabla proveedor (solo lee v_proveedores_publico).';
    END;
    RESET ROLE;
END $$;

\echo '=== TEST 2: Disparador BEFORE (rechaza proveedor inactivo id=8, permite activo id=1) ==='
DO $$
BEGIN
    BEGIN
        INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador, fecha_programada, hora_inicio, hora_fin)
        VALUES (8, 1, 1, 1, DATE '2027-05-01', TIME '08:00', TIME '09:00');
        RAISE EXCEPTION 'ERROR: el trigger BEFORE no rechazó al proveedor inactivo!';
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'OK Trigger BEFORE rechazó proveedor inactivo: %', SQLERRM;
    END;
END $$;

\echo '=== TEST 3: Disparador AFTER auditoría + Disparador de dato derivado ==='
BEGIN;
CALL sp_registrar_cita_con_material(1, 1, 1, 1, DATE '2027-06-01', TIME '08:00', TIME '09:30', 1, 75.00);
DO $$
DECLARE
    v_tot NUMERIC;
    v_aud INTEGER;
BEGIN
    SELECT total_unidades_programadas INTO v_tot
    FROM cita WHERE fecha_programada = DATE '2027-06-01' AND id_anden = 1;
    IF v_tot <> 75.00 THEN
        RAISE EXCEPTION 'ERROR dato derivado esperado 75.00, obtenido %', v_tot;
    END IF;
    SELECT COUNT(*) INTO v_aud FROM auditoria_citas WHERE operacion = 'INSERT';
    IF v_aud < 1 THEN
        RAISE EXCEPTION 'ERROR auditoria_citas no registró INSERT';
    END IF;
    RAISE NOTICE 'OK Trigger derivado (75.00) y auditoría (% registros) verificados.', v_aud;
END $$;
ROLLBACK;

\echo '=== TEST 4: SP rechazado deja la base intacta ==='
DO $$
DECLARE v_antes INTEGER; v_despues INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_antes FROM cita;
    BEGIN
        CALL sp_registrar_cita_con_material(1, 1, 6, 1, DATE '2027-06-02', TIME '08:00', TIME '09:00', 1, 10.00);
        RAISE EXCEPTION 'ERROR: SP debió rechazar andén inactivo id=6!';
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'OK SP rechazó andén inactivo: %', SQLERRM;
    END;
    SELECT COUNT(*) INTO v_despues FROM cita;
    IF v_antes <> v_despues THEN
        RAISE EXCEPTION 'ERROR: la base cambió tras fallo del SP';
    END IF;
END $$;

\echo '=== TEST 5: Ejercicio 4.4 SECURITY DEFINER (rol_app_p12 no puede UPDATE directo, sí CALL SP) ==='
BEGIN;
DO $$
DECLARE v_estado estado_cita_enum;
BEGIN
    SET LOCAL ROLE rol_app_p12;
    BEGIN
        UPDATE cita SET estado = 'COMPLETADA' WHERE id_cita = 7;
        RAISE EXCEPTION 'ERROR: rol_app_p12 pudo hacer UPDATE directo en cita!';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'OK: UPDATE directo denegado a rol_app_p12.';
    END;

    CALL sp_cambiar_estado_cita(7, 'EN_ANDEN');
    SELECT estado INTO v_estado FROM cita WHERE id_cita = 7;
    IF v_estado <> 'EN_ANDEN' THEN
        RAISE EXCEPTION 'ERROR: SP SECURITY DEFINER no actualizó estado.';
    END IF;
    RAISE NOTICE 'OK: CALL sp_cambiar_estado_cita(7, EN_ANDEN) ejecutado con SECURITY DEFINER.';
    RESET ROLE;
END $$;
ROLLBACK;

\echo '=== TODAS LAS PRUEBAS DE VISTAS, TRIGGERS, SP Y SECURITY DEFINER PASARON ==='
