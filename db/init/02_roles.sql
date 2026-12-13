-- =====================================================================
-- Roles y permisos (principio de mínimo privilegio)
-- Las contraseñas de abajo son SOLO de desarrollo. El backend las lee de
-- variables de entorno (archivo .env), nunca van en el código ni en el navegador.
-- =====================================================================

-- app_web: la usa el backend. Puede leer catálogos, crear citas y cambiar su estado.
-- No puede borrar nada ni tocar las recepciones.
CREATE ROLE app_web LOGIN PASSWORD 'app_web_dev';

-- analista: solo lectura, para consultas y reportes de KPIs.
CREATE ROLE analista LOGIN PASSWORD 'analista_dev';

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;

GRANT SELECT ON proveedor, transportista, anden, categoria_material, material,
                usuario, programador_cita, operador_anden
    TO app_web;

GRANT SELECT, INSERT ON cita, cita_material TO app_web;
GRANT UPDATE (estado) ON cita TO app_web;
GRANT USAGE ON SEQUENCE cita_id_cita_seq TO app_web;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO analista;
