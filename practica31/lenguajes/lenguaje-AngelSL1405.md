# Selección Individual de Lenguaje para el Backend

- **Integrante:** Angel Ignacio Saavedra Lopez (`@AngelSL1405`)
- **Boleta:** `2023630509` · **Grupo:** `3CV4`

## 1. Lenguaje elegido y justificación

Elijo **Python 3** para construir el backend del proyecto propio (`recibo-citas`). Lo elijo porque combina una sintaxis clara y concisa que reduce errores en lógica de validación, cuenta con un ecosistema maduro para desarrollo web y ciencia de datos (lo cual además unifica el stack con el proyecto asignado `Data_Warehouse_IJCOPI`), y facilita escribir pruebas unitarias rápidas con `unittest` para verificar reglas de negocio antes de tocar la base de datos.

## 2. Marco de trabajo y biblioteca de conexión a PostgreSQL

- **Marco de trabajo (framework):** **Flask**, por ser ligero, explícito y transparente para enseñar y controlar cada ruta HTTP, encabezados CORS, códigos de estado y plantillas HTML sin ocultar la interacción con SQL detrás de un ORM pesado.
- **Biblioteca de conexión a PostgreSQL 16:** **`psycopg`** (versión 3, o `psycopg2`), porque permite ejecutar consultas SQL parametrizadas seguras contra inyección SQL, controlar explícitamente transacciones (`with conn.transaction():` / `COMMIT` / `ROLLBACK`) y manejar errores nativos de restricciones (`UniqueViolation`, `CheckViolation`, `ForeignKeyViolation`) devolviendo mensajes claros al usuario.

## 3. Dos operaciones que el backend ofrecerá al sitio

1. **Registrar una nueva cita de recibo (`POST /api/citas`):**
   - **Datos que recibe (JSON):** `id_proveedor`, `id_transportista`, `id_anden`, `id_programador`, `fecha_programada`, `hora_inicio`, `hora_fin` y una lista no vacía `materiales` (`[{"id_material": 4, "cantidad_programada": 2}, ...]`).
   - **Qué hace y devuelve:** Valida horarios (`hora_fin > hora_inicio`) y cantidades positivas, abre una transacción en PostgreSQL con el rol de mínimo privilegio `app_web`, inserta en `cita` y en `cita_material`, y devuelve `201 Created` con `{"id_cita": 100, "estado": "PROGRAMADA"}` (o `400`/`409` con el motivo exacto si viola una restricción).

2. **Actualizar el estado operativo de una cita (`PATCH /api/citas/<id>/estado`):**
   - **Datos que recibe (JSON):** `{"estado": "EN_ANDEN"}` (valor permitido dentro de `PROGRAMADA`, `EN_ANDEN`, `COMPLETADA`, `CANCELADA`).
   - **Qué hace y devuelve:** Aprovechando el permiso mínimo `UPDATE (estado)` del rol `app_web`, actualiza únicamente la columna `estado` de la cita indicada y devuelve `200 OK` con el resumen actualizado de la cita (`id_cita`, `estado`), o `404 Not Found` / `400 Bad Request` si el folio o el estado no son válidos.
