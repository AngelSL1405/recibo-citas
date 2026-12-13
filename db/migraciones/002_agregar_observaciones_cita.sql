-- =====================================================================
-- Migración 002: la cita puede llevar una observación del programador.
-- La 001 es el esquema inicial (db/init/01_esquema.sql).
-- Se ejecuta A MANO sobre una base ya creada; no corre sola con Docker.
--   docker exec -i recibo_citas_db psql -U postgres -d recibo_citas < db/migraciones/002_agregar_observaciones_cita.sql
-- Es transaccional: si algo falla, no queda a medias.
-- =====================================================================
BEGIN;

ALTER TABLE cita
    ADD COLUMN observaciones VARCHAR(200);

ALTER TABLE cita
    ADD CONSTRAINT ck_cita_observaciones
    CHECK (observaciones IS NULL OR LENGTH(TRIM(observaciones)) > 0);

COMMIT;
