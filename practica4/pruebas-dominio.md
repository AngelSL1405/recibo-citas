# Ejercicio 1.5: Pruebas de Restricciones de Dominio

Script ejecutable: [`sql/pruebas-dominio.sql`](sql/pruebas-dominio.sql).  
Las salidas textuales reales de PostgreSQL 16 capturadas en el contenedor `pg-practica1` se guardan en [`../evidencias/p4_pruebas_dominio.txt`](../evidencias/p4_pruebas_dominio.txt).

| # | Restricción probada | Operación intentada | Resultado esperado | Regla del dominio protegida |
|---|---|---|---|---|
| 1 | `NOT NULL` | `INSERT INTO proveedor (rfc, nombre, correo) VALUES ('ZZZ010101AA1', NULL, 'ok@test.mx')` | Error `23502` (`null value in column "nombre" violates not-null constraint`) | Todo proveedor debe tener razón social. |
| 2 | `DEFAULT` | `INSERT INTO proveedor (rfc, nombre, correo) VALUES ('ZZZ010101AA2', 'Prueba Default', 'def@test.mx') RETURNING rfc, activo` | Inserción exitosa con `activo = t` (dentro de transacción revertida) | Un proveedor nuevo nace activo por omisión. |
| 3 | `UNIQUE` simple | Insertar un `proveedor` repitiendo un `rfc` ya existente | Error `23505` (`duplicate key value violates unique constraint "uq_proveedor_rfc"`) | No pueden existir dos proveedores con el mismo RFC. |
| 4 | `UNIQUE` compuesta | Insertar una `cita` con el mismo `(id_anden, fecha_programada, hora_inicio)` | Error `23505` (`duplicate key value violates unique constraint "uq_cita_anden_horario"`) | Un andén no puede tener doble reserva a la misma hora. |
| 5 | `CHECK` de rango (`dom_cantidad_pos`) | `INSERT INTO cita_material VALUES (1, 50, -10.00)` | Error `23514` (`value for domain dom_cantidad_pos violates check constraint`) | Toda cantidad programada debe ser estrictamente positiva. |
| 6 | `CHECK` de formato (`dom_correo`) | `INSERT INTO usuario (nombre, correo, tipo) VALUES ('Usuario Sin Arroba', 'usuario-invalido.mx', 'P')` | Error `23514` (`value for domain dom_correo violates check constraint`) | Todo correo debe cumplir sintaxis válida con `@` y dominio. |
| 7 | `CHECK` de formato (`dom_rfc_mx`) | `INSERT INTO proveedor (rfc, nombre, correo) VALUES ('12345', 'RFC Invalido', 'rfc@test.mx')` | Error `23514` (`value for domain dom_rfc_mx violates check constraint`) | El RFC debe cumplir estructura oficial mexicana de 12 o 13 caracteres. |
| 8 | Lista de valores (`ENUM`) | `INSERT INTO material (..., unidad_medida, ...) VALUES (..., 'TONELADA', 1)` | Error `22P02` (`invalid input value for enum unidad_medida_enum: "TONELADA"`) | Solo se aceptan unidades de medida del catálogo oficial. |
| 9 | `CHECK` entre columnas (`cita`) | Cita con `hora_inicio = 14:00`, `hora_fin = 13:00` | Error `23514` (`violates check constraint "ck_cita_horario"`) | La hora de cierre debe ser posterior a la hora de inicio. |
| 10 | `CHECK` entre columnas (`recepcion`) | Recepción con `fin_descarga` anterior a `inicio_descarga` | Error `23514` (`violates check constraint "ck_recepcion_tiempos"`) | La descarga no puede concluir antes de iniciar. |
