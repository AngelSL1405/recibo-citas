-- =====================================================================
-- Práctica 5 - Ejercicio 2.6 (Individual): Angel Ignacio Saavedra Lopez
-- Comparación ON DELETE RESTRICT vs ON DELETE CASCADE en fk_cita_proveedor
-- sobre una copia aislada (esquema temporal) con datos reales.
-- =====================================================================

BEGIN;

CREATE SCHEMA IF NOT EXISTS exp_p5;
SET search_path TO exp_p5, public;

CREATE TABLE proveedor AS SELECT * FROM public.proveedor;
ALTER TABLE proveedor ADD PRIMARY KEY (id_proveedor);

CREATE TABLE cita AS SELECT * FROM public.cita;
ALTER TABLE cita ADD PRIMARY KEY (id_cita);

CREATE TABLE cita_material AS SELECT * FROM public.cita_material;
ALTER TABLE cita_material ADD PRIMARY KEY (id_cita, id_material);

CREATE TABLE recepcion AS SELECT * FROM public.recepcion;
ALTER TABLE recepcion ADD PRIMARY KEY (id_cita);

CREATE TABLE recepcion_material AS SELECT * FROM public.recepcion_material;
ALTER TABLE recepcion_material ADD PRIMARY KEY (id_cita, id_material);

-- Configurar cadena en cascada desde cita hacia abajo, y cambiar proveedor->cita a CASCADE
ALTER TABLE cita ADD CONSTRAINT fk_exp_cita_prov
    FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON DELETE CASCADE;
ALTER TABLE cita_material ADD CONSTRAINT fk_exp_cm_cita
    FOREIGN KEY (id_cita) REFERENCES cita (id_cita) ON DELETE CASCADE;
ALTER TABLE recepcion ADD CONSTRAINT fk_exp_rec_cita
    FOREIGN KEY (id_cita) REFERENCES cita (id_cita) ON DELETE CASCADE;
ALTER TABLE recepcion_material ADD CONSTRAINT fk_exp_rm_rec
    FOREIGN KEY (id_cita) REFERENCES recepcion (id_cita) ON DELETE CASCADE;

\echo '=== Conteos ANTES de borrar proveedor id=1 con CASCADE ==='
SELECT
    (SELECT COUNT(*) FROM proveedor) AS proveedores,
    (SELECT COUNT(*) FROM cita) AS citas,
    (SELECT COUNT(*) FROM cita_material) AS cita_material,
    (SELECT COUNT(*) FROM recepcion) AS recepciones,
    (SELECT COUNT(*) FROM recepcion_material) AS recepcion_material;

DELETE FROM proveedor WHERE id_proveedor = 1;

\echo '=== Conteos DESPUÉS de borrar proveedor id=1 con CASCADE ==='
SELECT
    (SELECT COUNT(*) FROM proveedor) AS proveedores,
    (SELECT COUNT(*) FROM cita) AS citas,
    (SELECT COUNT(*) FROM cita_material) AS cita_material,
    (SELECT COUNT(*) FROM recepcion) AS recepciones,
    (SELECT COUNT(*) FROM recepcion_material) AS recepcion_material;

ROLLBACK;
