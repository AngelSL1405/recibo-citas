-- Reunión externa (LEFT JOIN): ¿Qué citas aún no tienen recepción (conservando las que INNER JOIN perdería)?
SELECT c.id_cita, c.estado, r.id_operador FROM cita c LEFT JOIN recepcion r ON r.id_cita = c.id_cita ORDER BY c.id_cita;
