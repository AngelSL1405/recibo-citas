# Identificación de Frontend y Backend en el Proyecto Asignado

**Proyecto asignado:** Consumo de agua en la Ciudad de México (`Data_Warehouse_IJCOPI`)
**Fork analizado:** `https://github.com/AngelSL1405/Data_Warehouse_IJCOPI`

## 1. Separación de carpetas y archivos (Frontend vs. Backend)

| Parte | Rutas en el repositorio | Lenguajes / Formatos | Función principal |
|---|---|---|---|
| **Frontend (estático / tablero)** | `docs/` (`index.html`, estilos CSS, scripts JS y archivos de datos `*.json` / `*.geojson`) | HTML5, CSS3, JavaScript (Leaflet / Chart.js) | Renderiza el mapa coroplético interactivo de alcaldías/colonias y gráficas de consumo en el navegador. |
| **Backend / ETL y almacén** | `warehouse/` (`compose.yml`, scripts SQL DDL y procesos ETL en Python) y `mejoras/` (`mejora1_detector_robusto.py`, `mejora2_vista_materializada.sql`) | Python 3, SQL (PostgreSQL 16), YAML (Docker) | Levanta PostgreSQL (`data_warehouse_cdmx`), limpia los 71,102 registros de SACMEX, carga las 70,886 filas en el esquema estrella y calcula indicadores/anomalías. |

## 2. Punto de conexión a la base de datos y biblioteca utilizada

- **Motor y contenedor:** PostgreSQL 16 definido en `warehouse/compose.yml` (contenedor `data_warehouse_cdmx`, puerto local `5433`, base `data_warehouse`).
- **Conexión desde código y CLI:** Los scripts de carga y análisis en Python se conectan a PostgreSQL usando la biblioteca **`psycopg2`** / **`sqlalchemy`** (o mediante `psql` en contenedor para scripts SQL como `mejoras/mejora2_vista_materializada.sql`), leyendo los parámetros de conexión (`host`, `port`, `dbname`, `user`, `password`) fuera del código público.

## 3. Tres peticiones observadas desde el navegador (Pestaña Red / DevTools)

Al cargar el tablero publicado (`https://angelsl1405.github.io/Data_Warehouse_IJCOPI/`), el navegador realiza peticiones HTTP hacia los recursos de datos del sitio:

| # | Dirección / Recurso solicitado | Método | Qué devuelve |
|---|---|---|---|
| 1 | `GET /Data_Warehouse_IJCOPI/` (`index.html`) | `GET` | `200 OK` — Documento HTML principal con la estructura del tablero y contenedores del mapa. |
| 2 | `GET /Data_Warehouse_IJCOPI/.../*.geojson` (geometrías territoriales) | `GET` | `200 OK` — Polígonos GeoJSON de alcaldías/colonias de la CDMX para dibujar las capas coropléticas en Leaflet. |
| 3 | `GET /Data_Warehouse_IJCOPI/.../*.json` (datos exportados de consumo) | `GET` | `200 OK` — Arreglo JSON con los volúmenes facturados agregados por ubicación y bimestre para alimentar gráficas y filtros en cliente. |

## 4. Qué quedaría fuera de servicio en un hospedaje puramente estático

Si solo se publica el frontend estático (como ocurre en GitHub Pages), el visitante puede explorar únicamente la **fotografía congelada** exportada previamente en JSON/GeoJSON. Quedan completamente fuera de servicio:
- La ejecución de consultas SQL dinámicas ad hoc y filtros arbitrarios contra PostgreSQL (`fact_consumo_agua`, `fact_clima` y `mv_consumo_colonia_bimestre`).
- La actualización en vivo del proceso ETL ante nuevos bimestres de SACMEX o nuevos datos climáticos de Open-Meteo.
- La ejecución bajo demanda del detector de anomalías `M_g` (`mejora1_detector_robusto.py`) y la persistencia de nuevos puntajes en `fact_anomalia_consumo`.
