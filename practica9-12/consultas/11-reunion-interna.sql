-- Reunión interna (INNER JOIN): ¿Qué citas tienen recepción física confirmada y qué operador las atendió?
SELECT c.id_cita, c.fecha_programada, u.nombre AS operador FROM cita c INNER JOIN recepcion r ON r.id_cita = c.id_cita INNER JOIN usuario u ON u.id_usuario = r.id_operador ORDER BY c.id_cita;
