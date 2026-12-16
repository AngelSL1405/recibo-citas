# Ejercicio 2.6 (Trabajo Individual): Comparación `RESTRICT` vs `CASCADE` en `fk_cita_proveedor`

**Integrante:** Angel Ignacio Saavedra Lopez (`@AngelSL1405`, Grupo `3CV4`)  
**Script reproducible:** [`../sql/05-experimento-AngelSL1405.sql`](../sql/05-experimento-AngelSL1405.sql)  
**Evidencia real:** [`../../evidencias/p5_experimento_AngelSL1405.txt`](../../evidencias/p5_experimento_AngelSL1405.txt)

## Relación elegida y experimento

Se eligió la relación **`fk_cita_proveedor`** (`cita.id_proveedor → proveedor.id_proveedor`), originalmente declarada con `ON DELETE RESTRICT`.

En una copia aislada (`SCHEMA exp_p5` dentro de una transacción con `ROLLBACK`), se cambió la acción a **`ON DELETE CASCADE`** manteniendo el cascado natural hacia abajo (`cita → cita_material`, `cita → recepcion → recepcion_material`) y se ejecutó:

```sql
DELETE FROM proveedor WHERE id_proveedor = 1;
```

## ¿Qué cambia, qué se pierde y cuál es la opción correcta?

- **Con `ON DELETE RESTRICT` (diseño real):** PostgreSQL bloquea la eliminación del proveedor `1` con error `23503` mientras exista al menos una cita asociada. No se pierde ningún dato operativo ni de auditoría.
- **Con `ON DELETE CASCADE` (experimento en copia):** Borrar **1 solo proveedor** dispara una cascada destructiva que elimina simultáneamente todas sus `cita`, todas las partidas de `cita_material`, todas sus `recepcion` y todos los conteos históricos de `recepcion_material` (con cantidades aceptadas y rechazadas).
- **Decisión para el dominio:** **`ON DELETE RESTRICT`** es la única opción correcta. En logística e inventarios nunca debe destruirse el historial de recepciones cuando se deja de trabajar con un proveedor; en su lugar, el proveedor se inactiva con `UPDATE proveedor SET activo = FALSE WHERE id_proveedor = 1;`, conservando íntegros los reportes de cumplimiento y merma.
