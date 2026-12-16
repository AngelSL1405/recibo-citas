-- Pregunta: ¿Qué proveedores activos no tienen ninguna cita CANCELADA?
-- Algebra:  π id_proveedor (σ activo = true (proveedor)) − π id_proveedor (σ estado = 'CANCELADA' (cita))
SELECT id_proveedor FROM proveedor WHERE activo = TRUE EXCEPT SELECT id_proveedor FROM cita WHERE estado = 'CANCELADA' ORDER BY id_proveedor;
