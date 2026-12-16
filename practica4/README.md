# Práctica 4: Implementación DDL, Restricciones de Dominio y Permisos (`recibo-citas`)

**Alumno:** Angel Ignacio Saavedra Lopez (`@AngelSL1405`, Grupo `3CV4`, ESCOM-IPN)  
**Motor:** PostgreSQL 16 (Docker Compose)  
**Datos:** Los datos del proyecto propio (`recibo_citas`) son **sintéticos** y deterministas (justificación de búsqueda previa en [`fuente.md`](fuente.md)); los datos del proyecto asignado (`Data_Warehouse_IJCOPI`) provienen de fuentes públicas reales (SACMEX / Datos Abiertos CDMX y Open-Meteo).

## Índice de entregables
- [`dominios.md`](dominios.md) — Catálogo de tipos de dato, `CREATE DOMAIN`, `ENUM` y reglas de negocio por columna.
- [`fuente.md`](fuente.md) — Búsqueda de fuentes públicas, justificación de generación sintética y correspondencia de campos.
- [`pruebas-dominio.md`](pruebas-dominio.md) — 10 pruebas de violación de restricciones de dominio (`sql/pruebas-dominio.sql`).
- [`permisos.md`](permisos.md) — Roles, usuarios, principio de mínimo privilegio, pruebas `GRANT`/`REVOKE` y matriz de permisos.
- [`migraciones/`](migraciones/) — Migraciones numeradas (`001-dominios.sql`, `002-referencias.sql`, `003-roles.sql`).
- [`poblar/poblar.py`](poblar/poblar.py) — Script de carga idempotente, transaccional y basado en `COPY FROM STDIN`.
- [`proyecto-asignado/analisis-y-dominios.md`](proyecto-asignado/analisis-y-dominios.md) — Validación del almacén CDMX y 3 restricciones de dominio probadas en copia.

## Ejecución reproducible (un solo comando de carga)

Con el contenedor `pg-practica1` activo y las migraciones aplicadas:

```powershell
$env:APP_DB_USER="usr_app_web"
$env:APP_DB_PASSWORD="TU_PASSWORD_APP"
$env:APP_DB_NAME="practica45"
py -3 practica4/poblar/poblar.py --benchmark
```

## Declaración de uso de IA generativa
Se empleó Gemini como apoyo en la redacción de la documentación Markdown y estructuración de scripts SQL/Python; todas las ejecuciones, pruebas y validaciones sobre Docker/PostgreSQL 16 fueron realizadas por el estudiante.
