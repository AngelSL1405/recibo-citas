-- Pregunta: ¿Cuántas combinaciones posibles (andén activo × categoría) existen? (muestra por qué × sin predicado multiplica filas)
-- Algebra:  π codigo (σ activo = true (anden)) × π nombre (categoria_material)
SELECT a.codigo, c.nombre AS categoria FROM (SELECT codigo FROM anden WHERE activo = TRUE) a CROSS JOIN (SELECT nombre FROM categoria_material) c ORDER BY a.codigo, c.nombre LIMIT 12;
