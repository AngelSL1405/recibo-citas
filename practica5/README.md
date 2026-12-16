# Práctica 5: Edición de Valores (DML) e Integridad Referencial (`recibo-citas`)

**Alumno:** Angel Ignacio Saavedra Lopez (`@AngelSL1405`, Grupo `3CV4`, ESCOM-IPN)

## Índice de entregables
- [`referencias.md`](referencias.md) — Catálogo de las 14 claves foráneas y justificación de acciones `ON DELETE` / `ON UPDATE`.
- [`pruebas-referenciales.md`](pruebas-referenciales.md) — Pruebas de `CASCADE`, `RESTRICT`, `SET NULL`, `ON UPDATE CASCADE`, orden de carga y verificación de cero huérfanos.
- [`edicion-de-valores.md`](edicion-de-valores.md) — `INSERT..SELECT`, `ON CONFLICT`, `UPDATE..FROM`, `CASE`, borrado físico vs lógico y transacciones con `SAVEPOINT`.
- [`integridad-almacen.md`](integridad-almacen.md) — Granularidad, FKs y cero huérfanos en `Data_Warehouse_IJCOPI`.
- [`integrantes/AngelSL1405.md`](integrantes/AngelSL1405.md) — Experimento individual comparando `RESTRICT` vs `CASCADE` en `fk_cita_proveedor`.
- [`sql/`](sql/) — Scripts SQL ejecutables (`01` a `05`).
