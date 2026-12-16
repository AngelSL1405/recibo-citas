-- Pregunta: ¿Qué proveedores han programado TODOS los materiales de la categoría 'Empaque'?
-- Algebra:  π id_proveedor, id_material (cita ⋈ cita_material) ÷ π id_material (σ nombre = 'Empaque' (material ⋈ categoria_material))
SELECT p.id_proveedor, p.nombre
FROM proveedor p
WHERE NOT EXISTS (
    SELECT m.id_material
    FROM material m
    JOIN categoria_material cat ON cat.id_categoria = m.id_categoria
    WHERE cat.nombre = 'Empaque'
      AND NOT EXISTS (
          SELECT 1
          FROM cita c
          JOIN cita_material cm ON cm.id_cita = c.id_cita
          WHERE c.id_proveedor = p.id_proveedor
            AND cm.id_material = m.id_material
      )
)
ORDER BY p.id_proveedor;
