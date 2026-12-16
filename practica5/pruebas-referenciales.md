# Ejercicio 2.3: Pruebas de Integridad Referencial y Cero Huérfanos

Scripts ejecutables: [`sql/01-pruebas-referenciales.sql`](sql/01-pruebas-referenciales.sql) y [`sql/02-verificacion-huerfanos.sql`](sql/02-verificacion-huerfanos.sql).  
Salidas reales capturadas sobre PostgreSQL 16: [`../evidencias/p5_pruebas_referenciales.txt`](../evidencias/p5_pruebas_referenciales.txt).

## Resumen de casos verificados

1. **`ON DELETE CASCADE` (`cita` → `cita_material`, `recepcion`, `recepcion_material`):** Dentro de una transacción revertida (`ROLLBACK`), se elimina `cita.id_cita = 1` y se constata que pasan de `1` cita, `2` partidas programadas, `1` recepción y `2` conteos recibidos a `0` en las cuatro tablas.
2. **`ON DELETE RESTRICT` (`proveedor` → `cita`):** `DELETE FROM proveedor WHERE id_proveedor = 1;` es rechazado por `fk_cita_proveedor`.
3. **`ON DELETE SET NULL` (`anden` → `operador_anden`):** Al eliminar un andén temporal `AND-99` asignado a un operador de prueba, `operador_anden.id_anden_base` pasa automáticamente a `NULL` sin borrar al operador.
4. **`ON UPDATE CASCADE` (`categoria_material` → `material`):** Al cambiar `id_categoria` de `1` a `999` en una transacción temporal, todos los materiales de esa categoría se actualizan automáticamente a `999`.
5. **`INSERT` con FK inexistente:** Insertar un `material` con `id_categoria = 99999` falla con `violates foreign key constraint "fk_material_categoria"`.
6. **Orden de carga:** Intentar insertar una `cita` antes de existir sus padres (`99999`) falla por FK; `poblar.py` resuelve esto cargando estrictamente en orden topológico (`proveedor`, `transportista`, `anden`, `categoria_material`, `material`, `usuario` → subtipos ISA → `cita` → `cita_material` → `recepcion` → `recepcion_material`).
7. **Comprobaciones vacías (0 filas):** Tanto `recibo_citas` (`practica45`) como `data_warehouse` arrojan **0** huérfanos, **0** duplicados en columnas únicas y **0** nulos en columnas `NOT NULL`.
