-- GROUP BY + HAVING: ¿Qué materiales acumulan al menos 1 unidad rechazada en recepciones?
SELECT m.sku, SUM(rm.cantidad_recibida) AS recibida, SUM(rm.cantidad_rechazada) AS rechazada FROM recepcion_material rm JOIN material m ON m.id_material = rm.id_material GROUP BY m.sku HAVING SUM(rm.cantidad_rechazada) > 0 ORDER BY rechazada DESC;
