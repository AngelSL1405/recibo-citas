-- Pregunta: ¿Qué citas programadas fueron atendidas por operadores con montacargas y tuvieron algún rechazo > 0?
-- Algebra:  π id_cita, sku, cantidad_rechazada (recepcion_material ⋈_(recepcion_material.id_cita = recepcion.id_cita ∧ cantidad_rechazada > 0) recepcion ⋈ material)
SELECT rm.id_cita, m.sku, rm.cantidad_rechazada, r.id_operador FROM recepcion_material rm JOIN recepcion r ON rm.id_cita = r.id_cita AND rm.cantidad_rechazada > 0 JOIN material m ON m.id_material = rm.id_material ORDER BY rm.id_cita;
