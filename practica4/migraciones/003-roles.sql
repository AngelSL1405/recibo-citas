-- =====================================================================
-- Práctica 4 - Migración 003: Roles, usuarios y principio de mínimo privilegio
-- Las contraseñas se inyectan con variables psql (-v app_pass=... etc.)
-- Nunca se guardan credenciales en el repositorio.
-- =====================================================================

-- Variables esperadas: :app_pass, :analista_pass, :admin_pass

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_app_web') THEN
        CREATE ROLE rol_app_web NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_analista') THEN
        CREATE ROLE rol_analista NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_admin_bd') THEN
        CREATE ROLE rol_admin_bd NOLOGIN;
    END IF;
END $$;

-- Crear usuarios de inicio de sesión sin contraseñas fijas en el script
SELECT format('CREATE ROLE usr_app_web LOGIN PASSWORD %L IN ROLE rol_app_web', :'app_pass')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'usr_app_web') \gexec

SELECT format('CREATE ROLE usr_analista LOGIN PASSWORD %L IN ROLE rol_analista', :'analista_pass')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'usr_analista') \gexec

SELECT format('CREATE ROLE usr_admin_bd LOGIN PASSWORD %L IN ROLE rol_admin_bd', :'admin_pass')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'usr_admin_bd') \gexec

-- Actualizar contraseñas si los usuarios ya existían (idempotente)
SELECT format('ALTER ROLE usr_app_web WITH PASSWORD %L', :'app_pass') \gexec
SELECT format('ALTER ROLE usr_analista WITH PASSWORD %L', :'analista_pass') \gexec
SELECT format('ALTER ROLE usr_admin_bd WITH PASSWORD %L', :'admin_pass') \gexec

-- Revocar permisos amplios de PUBLIC sobre el esquema
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Permisos de conexión a la base actual
SELECT format('GRANT CONNECT ON DATABASE %I TO rol_app_web, rol_analista, rol_admin_bd', current_database()) \gexec

-- 1. rol_app_web: operación transaccional (lee y escribe solo en tablas operativas y catálogos necesarios)
GRANT USAGE ON SCHEMA public TO rol_app_web;
GRANT SELECT, INSERT, UPDATE, DELETE ON
    proveedor, transportista, anden, categoria_material, material,
    usuario, programador_cita, operador_anden,
    cita, cita_material, recepcion, recepcion_material
TO rol_app_web;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO rol_app_web;

-- 2. rol_analista: consulta exclusivamente de solo lectura
GRANT USAGE ON SCHEMA public TO rol_analista;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_analista;

-- 3. rol_admin_bd: administración completa del esquema y objetos
GRANT ALL PRIVILEGES ON SCHEMA public TO rol_admin_bd;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO rol_admin_bd;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO rol_admin_bd;
