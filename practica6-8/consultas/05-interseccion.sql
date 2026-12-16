-- Pregunta: ¿Qué proveedores tienen citas COMPLETADA y además citas con prioridad ALTA?
-- Algebra:  π id_proveedor (σ estado = 'COMPLETADA' (cita)) ∩ π id_proveedor (σ prioridad = 'ALTA' (cita))
SELECT id_proveedor FROM cita WHERE estado = 'COMPLETADA' INTERSECT SELECT id_proveedor FROM cita WHERE prioridad = 'ALTA' ORDER BY id_proveedor;
