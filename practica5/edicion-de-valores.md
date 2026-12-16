# Ejercicio 2.4: Edición de Valores (DML) y Transacciones

Script ejecutable: [`sql/03-edicion-y-transacciones.sql`](sql/03-edicion-y-transacciones.sql).  
Evidencia real de ejecución en PostgreSQL 16: [`../evidencias/p5_edicion_transacciones.txt`](../evidencias/p5_edicion_transacciones.txt).

## Operaciones demostradas sobre `recibo_citas`

1. **`INSERT ... SELECT` y `INSERT ... ON CONFLICT DO UPDATE` (Upsert):** Reprogramación de una cita existente a una fecha futura (`2027-02-01`) y actualización idempotente de un proveedor existente por su clave natural `rfc`.
2. **`UPDATE ... FROM` y `UPDATE ... CASE`:** Elevación de prioridad a `'ALTA'` para citas `'EN_ANDEN'` cuyos proveedores están activos (`JOIN` con `proveedor`), seguida de una reclasificación integral con `CASE` (`URGENTE`, `ALTA`, `BAJA`, `NORMAL`).
3. **`DELETE` con subconsulta vs borrado lógico (`eliminado = TRUE`):**
   - **Cuándo conviene el borrado lógico:** En citas ya ejecutadas o canceladas con valor de auditoría (KPIs de puntualidad, merma y cumplimiento de proveedores).
   - **Qué se pierde al borrar físicamente:** Debido a `ON DELETE CASCADE` en `cita_material`, `recepcion` y `recepcion_material`, un `DELETE` sobre `cita` borra irreversiblemente el detalle de mercancía y los tiempos de descarga. El `DELETE` físico solo es seguro sobre citas `CANCELADA` sin recepción asociada.
4. **Transacción multi-tabla con `SAVEPOINT`:** Inserta una nueva cita y su primer material, crea `SAVEPOINT sp_antes_segundo_material`, inserta un segundo material erróneo, revierte únicamente ese paso con `ROLLBACK TO SAVEPOINT`, inserta el material correcto y valida el estado final.
5. **Transacción fallida a la mitad:** Inserta una cita válida y luego intenta insertar una partida con cantidad `-15.00` (viola `dom_cantidad_pos`); PostgreSQL aborta la transacción y el conteo de `cita` permanece idéntico al inicial.
