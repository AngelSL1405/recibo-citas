-- =====================================================================
-- Práctica 4 - Migración 001: Dominios reutilizables, ENUMs y CHECKs
-- Proyecto: Sistema de Citas de Recibo de Materiales (recibo_citas)
-- Motor: PostgreSQL 16
-- =====================================================================

BEGIN;

-- 1. Dominios reutilizables (evitan duplicar reglas de formato y rango)
DO $$ BEGIN
    CREATE DOMAIN dom_correo AS VARCHAR(120)
        CHECK (VALUE ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE DOMAIN dom_rfc_mx AS VARCHAR(13)
        CHECK (VALUE ~ '^[A-Z&Ñ]{3,4}[0-9]{6}[A-Z0-9]{3}$');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE DOMAIN dom_telefono_mx AS VARCHAR(15)
        CHECK (VALUE ~ '^[0-9]{10,15}$');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE DOMAIN dom_cantidad_pos AS NUMERIC(12,2)
        CHECK (VALUE > 0);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE DOMAIN dom_cantidad_no_neg AS NUMERIC(12,2)
        CHECK (VALUE >= 0);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- 2. Tipos enumerados para catálogos cerrados del dominio
DO $$ BEGIN
    CREATE TYPE unidad_medida_enum AS ENUM ('PZA', 'KG', 'LT', 'CAJA');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE estado_cita_enum AS ENUM ('PROGRAMADA', 'EN_ANDEN', 'COMPLETADA', 'CANCELADA');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- 3. Aplicar dominios y restricciones adicionales con ALTER TABLE
ALTER TABLE proveedor
    DROP CONSTRAINT IF EXISTS ck_proveedor_rfc_len,
    DROP CONSTRAINT IF EXISTS ck_proveedor_correo,
    ALTER COLUMN rfc TYPE dom_rfc_mx,
    ALTER COLUMN correo TYPE dom_correo;

ALTER TABLE transportista
    DROP CONSTRAINT IF EXISTS ck_transportista_tel,
    ALTER COLUMN telefono TYPE dom_telefono_mx;

ALTER TABLE usuario
    DROP CONSTRAINT IF EXISTS ck_usuario_correo,
    ALTER COLUMN correo TYPE dom_correo;

ALTER TABLE anden
    DROP CONSTRAINT IF EXISTS ck_anden_codigo_fmt,
    ADD CONSTRAINT ck_anden_codigo_fmt CHECK (codigo ~ '^AND-[0-9]{2}$');

ALTER TABLE material
    DROP CONSTRAINT IF EXISTS ck_material_unidad,
    ALTER COLUMN unidad_medida TYPE unidad_medida_enum USING unidad_medida::unidad_medida_enum,
    DROP CONSTRAINT IF EXISTS ck_material_sku_fmt,
    ADD CONSTRAINT ck_material_sku_fmt CHECK (sku ~ '^[A-Z0-9-]{4,30}$');

ALTER TABLE cita
    DROP CONSTRAINT IF EXISTS ck_cita_estado,
    ALTER COLUMN estado DROP DEFAULT,
    ALTER COLUMN estado TYPE estado_cita_enum USING estado::estado_cita_enum,
    ALTER COLUMN estado SET DEFAULT 'PROGRAMADA'::estado_cita_enum,
    ADD COLUMN IF NOT EXISTS prioridad VARCHAR(10) NOT NULL DEFAULT 'NORMAL',
    ADD COLUMN IF NOT EXISTS eliminado BOOLEAN NOT NULL DEFAULT FALSE,
    DROP CONSTRAINT IF EXISTS ck_cita_prioridad,
    ADD CONSTRAINT ck_cita_prioridad CHECK (prioridad IN ('BAJA', 'NORMAL', 'ALTA', 'URGENTE')),
    DROP CONSTRAINT IF EXISTS ck_cita_fecha_rango,
    ADD CONSTRAINT ck_cita_fecha_rango CHECK (fecha_programada >= DATE '2024-01-01' AND fecha_programada <= DATE '2030-12-31');

ALTER TABLE cita_material
    DROP CONSTRAINT IF EXISTS ck_cita_material_cant,
    ALTER COLUMN cantidad_programada TYPE dom_cantidad_pos;

ALTER TABLE recepcion_material
    DROP CONSTRAINT IF EXISTS ck_rec_mat_recibida,
    DROP CONSTRAINT IF EXISTS ck_rec_mat_rechazada,
    ALTER COLUMN cantidad_recibida TYPE dom_cantidad_no_neg,
    ALTER COLUMN cantidad_rechazada DROP DEFAULT,
    ALTER COLUMN cantidad_rechazada TYPE dom_cantidad_no_neg,
    ALTER COLUMN cantidad_rechazada SET DEFAULT 0,
    DROP CONSTRAINT IF EXISTS ck_rec_mat_total_pos,
    ADD CONSTRAINT ck_rec_mat_total_pos CHECK (cantidad_recibida + cantidad_rechazada > 0);

COMMIT;
