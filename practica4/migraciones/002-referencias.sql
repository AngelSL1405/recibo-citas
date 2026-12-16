-- =====================================================================
-- Práctica 4/5 - Migración 002: Documentación y refuerzo referencial
-- =====================================================================

BEGIN;

-- Asegurar que recepcion_material también mantenga integridad explícita
-- y documentar las reglas de negocio en cada clave foránea del catálogo.
COMMENT ON CONSTRAINT fk_material_categoria ON material IS
    'RESTRICT: no se elimina una categoría con materiales activos; CASCADE en actualización de clave.';
COMMENT ON CONSTRAINT fk_programador_usuario ON programador_cita IS
    'CASCADE: subtipo ISA disjunto/total; el perfil desaparece si se elimina el usuario padre.';
COMMENT ON CONSTRAINT fk_operador_usuario ON operador_anden IS
    'CASCADE: subtipo ISA disjunto/total; el perfil desaparece si se elimina el usuario padre.';
COMMENT ON CONSTRAINT fk_operador_anden ON operador_anden IS
    'SET NULL: el andén base es opcional (0..1); el operador sobrevive si el andén se da de baja.';
COMMENT ON CONSTRAINT fk_cita_proveedor ON cita IS
    'RESTRICT: preserva auditoría de citas históricas de un proveedor.';
COMMENT ON CONSTRAINT fk_cita_transportista ON cita IS
    'RESTRICT: preserva auditoría de citas ejecutadas por un transportista.';
COMMENT ON CONSTRAINT fk_cita_anden ON cita IS
    'RESTRICT: impide borrar un andén con citas registradas.';
COMMENT ON CONSTRAINT fk_cita_programador ON cita IS
    'RESTRICT: impide borrar a un programador que agendó citas.';
COMMENT ON CONSTRAINT fk_cita_material_cita ON cita_material IS
    'CASCADE: partida de detalle dependiente de la cita padre.';
COMMENT ON CONSTRAINT fk_cita_material_material ON cita_material IS
    'RESTRICT: impide eliminar un material incluido en citas.';
COMMENT ON CONSTRAINT fk_recepcion_cita ON recepcion IS
    'CASCADE: entidad dependiente 1:1 opcional de cita.';
COMMENT ON CONSTRAINT fk_recepcion_operador ON recepcion IS
    'RESTRICT: preserva trazabilidad del operador que descargó la unidad.';
COMMENT ON CONSTRAINT fk_rec_mat_recepcion ON recepcion_material IS
    'CASCADE: detalle de conteo dependiente de la recepción.';
COMMENT ON CONSTRAINT fk_rec_mat_cita_material ON recepcion_material IS
    'CASCADE: solo se puede recibir material previamente programado en la misma cita.';

COMMIT;
