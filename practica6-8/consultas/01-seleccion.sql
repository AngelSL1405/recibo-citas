-- Pregunta: ¿Qué citas están en estado COMPLETADA?
-- Algebra:  σ estado = 'COMPLETADA' (cita)
SELECT id_cita, id_proveedor, fecha_programada, estado FROM cita WHERE estado = 'COMPLETADA' ORDER BY id_cita;
