-- Pregunta: ¿Qué citas existen junto con su operador de recepción si ya fueron descargadas (conservando citas sin recepción)?
-- Algebra:  π id_cita, estado, id_operador (cita ⟕ recepcion)
SELECT c.id_cita, c.estado, r.id_operador, r.hora_llegada FROM cita c LEFT OUTER JOIN recepcion r ON r.id_cita = c.id_cita ORDER BY c.id_cita;
