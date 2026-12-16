-- Función de ventana SUM() OVER: Acumulado cronológico de unidades programadas por fecha.
SELECT c.fecha_programada, SUM(cm.cantidad_programada) AS unidades_dia, SUM(SUM(cm.cantidad_programada)) OVER (ORDER BY c.fecha_programada) AS acumulado FROM cita c JOIN cita_material cm ON cm.id_cita = c.id_cita GROUP BY c.fecha_programada ORDER BY c.fecha_programada;
