# Citas de recibo de materiales

Proyecto propio de Bases de Datos (ESCOM-IPN). Sistema para programar las citas en las que los
proveedores entregan material a un almacén, y registrar lo que realmente pasó en cada recepción
(llegada, espera, descarga, cantidades rechazadas). Los datos son ficticios.

## Levantar la base de datos

Necesitas Docker Desktop abierto. Desde esta carpeta:

```
docker compose up -d
```

La primera vez, Docker crea la base `recibo_citas` y corre solos los scripts de `db/init/`
en orden: `01_esquema.sql`, `02_roles.sql`, `03_datos.sql`. Escucha en el puerto **5434**.

Verifica que cargó (debe dar 96 citas):

```
docker exec -it recibo_citas_db psql -U postgres -d recibo_citas -c "SELECT COUNT(*) FROM cita;"
```

Para borrar todo y empezar de cero (los scripts de `init/` solo corren con una base nueva):

```
docker compose down -v
docker compose up -d
```

## Contenido

| Archivo | Para qué sirve |
| --- | --- |
| `db/init/01_esquema.sql` | Tablas, llaves primarias y foráneas, restricciones CHECK y UNIQUE, acciones referenciales |
| `db/init/02_roles.sql` | Roles `app_web` (backend) y `analista` (solo lectura) con permisos mínimos |
| `db/init/03_datos.sql` | Datos ficticios: 8 proveedores, 16 materiales, 96 citas, 75 recepciones |
| `db/migraciones/002_agregar_observaciones_cita.sql` | Migración transaccional que agrega `observaciones` a `cita` |
| `docker-compose.yml` | PostgreSQL 16 en Docker |
| `app/app.py` | Backend Flask: rutas de la web y de la API |
| `app/db.py` | Todo el acceso a PostgreSQL (consultas con parámetros, transacción) |
| `app/validacion.py` | Validación de lo que manda el formulario |
| `app/templates/index.html` | Formulario de registro y tabla de últimas citas |

## Modelo

- Catálogos: `proveedor`, `transportista`, `anden`, `categoria_material`, `material`.
- Jerarquía (EER): `usuario` se especializa en `programador_cita` u `operador_anden` (disjunta y total).
- `cita` (lo programado) y `cita_material` (relación muchos a muchos: qué material trae cada cita).
- `recepcion` (lo real, 1:1 con la cita) y `recepcion_material` (recibido y rechazado por material).
  Una llave foránea compuesta impide recibir un material que no estaba en la cita.

## Correr la aplicación web

Con la base de datos arriba (`docker compose up -d`), en PowerShell, desde esta carpeta:

```
cd app
py -3 -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
copy .env.example .env
.venv\Scripts\python app.py
```

Abre http://127.0.0.1:5050 . En Ubuntu: `python3 -m venv .venv`, `.venv/bin/pip install -r requirements.txt`,
`cp .env.example .env` y `.venv/bin/python app.py`.

## Cómo viaja un registro

1. El formulario manda un `POST /api/citas` con JSON.
2. Flask lo valida (`validacion.py`) y responde 400 con mensajes si algo está mal.
3. `db.py` abre una conexión con el rol `app_web` e inserta la cita y sus materiales en una sola
   transacción, con parámetros (sin inyección SQL). Si algo falla, `ROLLBACK`: no queda nada a medias.
4. Si la base rechaza el dato (andén ocupado, FK inexistente…), la API responde 409, 400 o 422.
5. Para comprobarlo en el gestor, la página muestra la consulta lista:
   `SELECT * FROM cita WHERE id_cita = N;`

## Conexión y credenciales

Las credenciales viven solo en el servidor, en `app/.env` (no se sube a GitHub: está en `.gitignore`).
El navegador solo habla con Flask y nunca ve la contraseña ni la dirección de la base.

- `app_web`: lee catálogos, crea citas y cambia su estado. No borra nada.
- `analista`: solo lectura.

Las contraseñas de `02_roles.sql` y `.env.example` son de desarrollo.
