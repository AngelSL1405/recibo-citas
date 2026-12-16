-- Subconsulta escalar en WHERE: ¿Qué partidas programadas superan el promedio general?
SELECT id_cita, id_material, cantidad_programada FROM cita_material WHERE cantidad_programada > (SELECT AVG(cantidad_programada) FROM cita_material) ORDER BY cantidad_programada DESC;
