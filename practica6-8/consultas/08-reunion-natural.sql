-- Pregunta: ¿Qué materiales y cantidades están programados en cada cita?
-- Algebra:  π id_cita, fecha_programada, sku, cantidad_programada (cita ⋈ cita_material ⋈ material)
SELECT id_cita, fecha_programada, sku, cantidad_programada FROM cita NATURAL JOIN cita_material NATURAL JOIN material ORDER BY id_cita, sku;
