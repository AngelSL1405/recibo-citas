-- Correlacionada NOT EXISTS: ¿Qué andenes activos no tienen citas CANCELADA?
SELECT a.id_anden, a.codigo FROM anden a WHERE a.activo = TRUE AND NOT EXISTS (SELECT 1 FROM cita c WHERE c.id_anden = a.id_anden AND c.estado = 'CANCELADA') ORDER BY a.codigo;
