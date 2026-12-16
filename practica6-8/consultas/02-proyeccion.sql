-- Pregunta: ¿Qué códigos de andén y estatus de disponibilidad existen?
-- Algebra:  π codigo, activo (anden)
SELECT DISTINCT codigo, activo FROM anden ORDER BY codigo;
