-- Subconsulta IN en WHERE: ¿Qué citas pertenecen a proveedores que tienen al menos una cita COMPLETADA?
SELECT id_cita, id_proveedor, estado FROM cita WHERE id_proveedor IN (SELECT DISTINCT id_proveedor FROM cita WHERE estado = 'COMPLETADA') ORDER BY id_cita;
