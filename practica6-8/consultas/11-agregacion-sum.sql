-- Pregunta: ¿Cuál es la cantidad total programada por material (SKU)?
-- Algebra:  γ sku; SUM(cantidad_programada)→total_programado (cita_material ⋈ material)
SELECT m.sku, SUM(cm.cantidad_programada) AS total_programado FROM cita_material cm JOIN material m ON m.id_material = cm.id_material GROUP BY m.sku ORDER BY total_programado DESC;
