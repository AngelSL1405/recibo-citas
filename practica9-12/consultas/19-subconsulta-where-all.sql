-- Subconsulta ALL en WHERE: ¿Qué partida tiene una cantidad programada mayor o igual a todas las demás?
SELECT id_cita, id_material, cantidad_programada FROM cita_material WHERE cantidad_programada >= ALL (SELECT cantidad_programada FROM cita_material);
