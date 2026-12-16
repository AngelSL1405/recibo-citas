-- Subconsulta en FROM: ¿Cuál es el promedio de unidades totales por cita?
SELECT ROUND(AVG(total_cita), 2) AS promedio_unidades_por_cita, MAX(total_cita) AS max_por_cita FROM (SELECT id_cita, SUM(cantidad_programada) AS total_cita FROM cita_material GROUP BY id_cita) t;
