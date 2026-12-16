# Ejercicios 4.3 y 4.4: Procedimientos Almacenados y `SECURITY DEFINER`

Implementación: [`migraciones/006-procedimientos.sql`](migraciones/006-procedimientos.sql) · Pruebas automáticas: [`pruebas/04-pruebas-p12.sql`](pruebas/04-pruebas-p12.sql).

## 1. Dos procedimientos almacenados (`PL/pgSQL`)

1. **`sp_registrar_cita_con_material(...)`:** Recibe los datos de una cita y su primera partida, valida `cantidad > 0` y que el andén esté activo (`anden.activo = TRUE`), e inserta en `cita` y `cita_material`. Si falla cualquier validación (por ejemplo, andén inactivo `id=6`), revierte por completo dejando el conteo de tablas intacto.
2. **`sp_cambiar_estado_cita(p_id_cita, p_nuevo_estado)` (`SECURITY DEFINER`):** Impide reactivar citas `CANCELADA` y ejecuta el `UPDATE` con privilegios del dueño del procedimiento, encapsulando la lógica de transición de estados.

**Portabilidad:** `PL/pgSQL` es propio de PostgreSQL. Al migrar a MySQL habría que reescribir la cabecera (`DELIMITER // CREATE PROCEDURE`), cambiar `RAISE EXCEPTION` por `SIGNAL SQLSTATE '45000'`, y eliminar `RETURNING ... INTO` usando `LAST_INSERT_ID()`. SQLite no soporta procedimientos almacenados nativos.

## 2. Matriz de permisos actualizada (Ejercicio 4.4)

Al rol `rol_app_p12` se le revocó `INSERT, UPDATE, DELETE` directo sobre `cita` y se le otorgó `EXECUTE ON PROCEDURE sp_cambiar_estado_cita`:

| Objeto | `rol_app_p12` | `rol_consulta_p9` | `rol_admin_bd` |
|---|---|---|---|
| `cita` (tabla directa) | `SELECT` solamente (`UPDATE` denegado) | Sin acceso | `ALL` |
| `proveedor` (tabla directa) | Sin acceso | **Denegado** | `ALL` |
| `v_proveedores_publico` (vista) | Sin acceso | `SELECT` | `ALL` |
| `sp_cambiar_estado_cita` (SP) | **`EXECUTE`** (`SECURITY DEFINER`) | Denegado | `ALL` |
