-- Condición LIKE: ¿Qué materiales pertenecen a la familia de empaque según su SKU ('EMP-%')?
SELECT id_material, sku, descripcion FROM material WHERE sku LIKE 'EMP-%' ORDER BY sku;
