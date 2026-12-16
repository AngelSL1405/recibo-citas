-- Conjuntos EXCEPT: ¿Qué materiales del catálogo no han sido recibidos todavía en ninguna recepción?
SELECT id_material, sku FROM material EXCEPT SELECT m.id_material, m.sku FROM material m JOIN recepcion_material rm ON rm.id_material = m.id_material ORDER BY id_material;
