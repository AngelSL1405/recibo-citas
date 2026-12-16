-- Correlacionada EXISTS: ¿Qué proveedores tienen al menos una recepción con rechazo > 0?
SELECT p.id_proveedor, p.nombre FROM proveedor p WHERE EXISTS (SELECT 1 FROM cita c JOIN recepcion_material rm ON rm.id_cita = c.id_cita WHERE c.id_proveedor = p.id_proveedor AND rm.cantidad_rechazada > 0) ORDER BY p.id_proveedor;
