-- =====================================================================
-- Práctica 5 - Ejercicio 2.3 (punto 4): Comprobaciones que deben salir vacías
-- =====================================================================

\echo '=== 1. Claves foráneas huérfanas en recibo_citas (debe dar 0 filas) ==='
SELECT 'material->categoria' AS relacion, m.id_material AS id_huerfano
FROM material m LEFT JOIN categoria_material c ON c.id_categoria = m.id_categoria
WHERE c.id_categoria IS NULL
UNION ALL
SELECT 'cita->proveedor', ci.id_cita
FROM cita ci LEFT JOIN proveedor p ON p.id_proveedor = ci.id_proveedor
WHERE p.id_proveedor IS NULL
UNION ALL
SELECT 'cita_material->cita', cm.id_cita
FROM cita_material cm LEFT JOIN cita ci ON ci.id_cita = cm.id_cita
WHERE ci.id_cita IS NULL
UNION ALL
SELECT 'recepcion->cita', r.id_cita
FROM recepcion r LEFT JOIN cita ci ON ci.id_cita = r.id_cita
WHERE ci.id_cita IS NULL
UNION ALL
SELECT 'recepcion_material->cita_material', rm.id_cita
FROM recepcion_material rm
LEFT JOIN cita_material cm ON cm.id_cita = rm.id_cita AND cm.id_material = rm.id_material
WHERE cm.id_cita IS NULL;

\echo '=== 2. Duplicados en columnas únicas (debe dar 0 filas) ==='
SELECT 'proveedor.rfc' AS columna, rfc AS valor, COUNT(*) FROM proveedor GROUP BY rfc HAVING COUNT(*) > 1
UNION ALL
SELECT 'material.sku', sku, COUNT(*) FROM material GROUP BY sku HAVING COUNT(*) > 1
UNION ALL
SELECT 'usuario.correo', correo, COUNT(*) FROM usuario GROUP BY correo HAVING COUNT(*) > 1;

\echo '=== 3. Nulos en columnas obligatorias (debe dar 0) ==='
SELECT
    (SELECT COUNT(*) FROM proveedor WHERE rfc IS NULL OR nombre IS NULL OR correo IS NULL) +
    (SELECT COUNT(*) FROM cita WHERE id_proveedor IS NULL OR fecha_programada IS NULL OR estado IS NULL) +
    (SELECT COUNT(*) FROM recepcion WHERE hora_llegada IS NULL OR fin_descarga IS NULL) AS total_nulos_invalidos;
