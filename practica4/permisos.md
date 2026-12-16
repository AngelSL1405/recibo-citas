# Ejercicio 1.6: Usuarios, Roles y Principio de Mínimo Privilegio

Script de creación de roles y privilegios: [`migraciones/003-roles.sql`](migraciones/003-roles.sql).  
Evidencia real de pruebas permitidas, denegadas y `REVOKE`: [`../evidencias/p4_permisos.txt`](../evidencias/p4_permisos.txt).

## 1. Roles definidos y propósito

1. **`rol_app_web` (`usr_app_web`):** Rol operativo que usa la aplicación Flask y el script `poblar.py`. Tiene permisos DML (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) y uso de secuencias exclusivamente sobre las 12 tablas del dominio, sin permiso `CREATE`/`DROP` ni superusuario.
2. **`rol_analista` (`usr_analista`):** Rol de consulta para reportes e indicadores de cumplimiento de proveedores y tiempos de descarga. Solo tiene `SELECT`.
3. **`rol_admin_bd` (`usr_admin_bd`):** Rol de administración del esquema `public` para aplicar migraciones DDL (`ALTER TABLE`, índices, mantenimiento).

Todas las contraseñas se inyectan mediante variables de entorno (`APP_DB_PASSWORD`, `ANALISTA_DB_PASSWORD`, `ADMIN_DB_PASSWORD`) y nunca se guardan en el repositorio.

## 2. Matriz de permisos (Rol × Tabla)

| Tabla | `rol_app_web` | `rol_analista` | `rol_admin_bd` |
|---|---|---|---|
| `proveedor` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `transportista` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `anden` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `categoria_material` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `material` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `usuario` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `programador_cita` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `operador_anden` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `cita` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `cita_material` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `recepcion` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| `recepcion_material` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | `ALL` (DML + DDL) |
| **DDL (`CREATE`/`DROP`)** | Denegado | Denegado | Permitido |

## 3. Pruebas ejecutadas (Permitida, Denegada y `REVOKE`)

- **`usr_app_web`:** `SELECT COUNT(*) FROM cita;` (permitida) vs `CREATE TABLE prueba_no_autorizada (id int);` (denegada: `permission denied for schema public`).
- **`usr_analista`:** `SELECT COUNT(*) FROM proveedor;` (permitida) vs `DELETE FROM proveedor WHERE id_proveedor = 1;` (denegada: `permission denied for table proveedor`).
- **`usr_admin_bd`:** `CREATE TABLE tmp_admin_ok (id int); DROP TABLE tmp_admin_ok;` (permitida).
- **Prueba de `REVOKE`:** Se revoca `DELETE` sobre `proveedor` a `rol_app_web` (`REVOKE DELETE ON proveedor FROM rol_app_web;`), se comprueba que `DELETE FROM proveedor WHERE id_proveedor = -1;` falla con `permission denied for table proveedor`, y posteriormente se restaura si la operación lo requiere.
