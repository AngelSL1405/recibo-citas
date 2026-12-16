-- Proyección con DISTINCT: ¿Qué combinaciones únicas de estado y prioridad tienen las citas?
SELECT DISTINCT estado, prioridad FROM cita ORDER BY estado, prioridad;
