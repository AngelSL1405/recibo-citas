-- Pregunta: ¿Qué materiales se miden en PZA (solo SKU y descripción)?
-- Algebra:  π sku, descripcion (σ unidad_medida = 'PZA' (material))
SELECT sku, descripcion FROM material WHERE unidad_medida = 'PZA' ORDER BY sku;
