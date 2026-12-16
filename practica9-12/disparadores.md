# Parte 4 (Práctica 12): Disparadores (`TRIGGER`)

Implementación ejecutable: [`migraciones/005-disparadores.sql`](migraciones/005-disparadores.sql) · Pruebas automáticas: [`pruebas/04-pruebas-p12.sql`](pruebas/04-pruebas-p12.sql).

## Ejercicio 4.2: Tres disparadores en `recibo_citas`

| Disparador | Momento / Nivel | Regla del dominio | ¿Por qué no bastaba `CHECK` / `UNIQUE` / `FK`? | Impacto en carga masiva (100k filas) |
|---|---|---|---|---|
| `trg_cita_validar_proveedor_activo` | `BEFORE INSERT/UPDATE` (`FOR EACH ROW`) | No se puede agendar una cita para un proveedor con `activo = FALSE`. | Un `CHECK` en PostgreSQL no puede consultar columnas de otra tabla (`proveedor.activo`), y la `FK` solo valida existencia, no estatus. | Ejecuta 100k búsquedas por PK en `proveedor`; en cargas masivas conviene pre-validar en *staging*. |
| `trg_cita_auditoria` | `AFTER INSERT/UPDATE/DELETE` (`FOR EACH ROW`) | Registrar en `auditoria_citas` quién cambió qué estado y cuándo. | Las restricciones declarativas validan, pero no escriben bitácoras en tablas secundarias. | Genera 100k inserciones extra en `auditoria_citas` (duplica I/O WAL). |
| `trg_cita_mantener_total_unidades` | `AFTER INSERT/UPDATE/DELETE` (`FOR EACH ROW`) | Mantener actualizado `cita.total_unidades_programadas`. | Permite consultar carga total por andén sin recalcular `SUM` sobre millones de partidas. | 100k `UPDATE` fila por fila sobre `cita`; para cargas masivas conviene deshabilitar temporalmente y recalcular con un solo `UPDATE ... GROUP BY`. |

## Ejercicio 4.1: Nota sobre `grupos.inscritos` (PostgreSQL vs MySQL en `ON DELETE CASCADE`)

En PostgreSQL 16, los borrados en cascada disparados por `ON DELETE CASCADE` **sí activan** los disparadores `AFTER DELETE` sobre la tabla hija (`inscripciones`), por lo que mantener `grupos.inscritos` mediante disparadores `AFTER INSERT / DELETE / UPDATE OF id_grupo` conserva el conteo 100% cuadrado incluso al eliminar un estudiante. En MySQL/MariaDB, los borrados en cascada por FK no disparan triggers en la tabla hija, por lo que allí se debe agregar también un disparador `BEFORE DELETE` en `estudiantes` o realizar la baja mediante procedimiento almacenado.
