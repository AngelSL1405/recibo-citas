-- Agregadas SUM/AVG/MIN/MAX: ¿Cuál es el resumen de cantidades programadas en todas las citas?
SELECT COUNT(*) AS partidas, SUM(cantidad_programada) AS total, ROUND(AVG(cantidad_programada), 2) AS promedio, MIN(cantidad_programada) AS minimo, MAX(cantidad_programada) AS maximo FROM cita_material;
