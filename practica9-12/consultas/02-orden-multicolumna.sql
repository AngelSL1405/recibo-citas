-- Orden multicolumna: ¿Cuáles son las citas ordenadas por prioridad y fecha descendente?
SELECT id_cita, fecha_programada, prioridad, estado FROM cita ORDER BY prioridad ASC, fecha_programada DESC LIMIT 10;
