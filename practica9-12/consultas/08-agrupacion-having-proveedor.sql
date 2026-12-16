-- GROUP BY + HAVING: ¿Qué proveedores tienen más de 1 cita registrada?
SELECT p.nombre, COUNT(c.id_cita) AS total_citas FROM proveedor p JOIN cita c ON c.id_proveedor = p.id_proveedor GROUP BY p.nombre HAVING COUNT(c.id_cita) > 1 ORDER BY total_citas DESC;
