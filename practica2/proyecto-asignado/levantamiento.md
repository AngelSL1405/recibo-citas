# Levantamiento del Proyecto Asignado (`Data_Warehouse_IJCOPI`)

- **Proyecto asignado:** Consumo de agua en la Ciudad de México (SACMEX)
- **Repositorio base:** `https://github.com/gabrielhuav/Data_Warehouse_IJCOPI`
- **Fork del alumno:** `https://github.com/AngelSL1405/Data_Warehouse_IJCOPI`
- **Confirmación (commit) puesta en funcionamiento:** `ec9579e`

## 1. Requisitos previos
- Windows 10/11 con PowerShell 5.1
- Docker Desktop activo con soporte WSL2
- Git y Python 3 (`py -3`) con `numpy`, `pandas` y `matplotlib`

## 2. Pasos exactos ejecutados
1. Se realizó el fork del repositorio base en GitHub (`AngelSL1405/Data_Warehouse_IJCOPI`) y se clonó localmente:
   ```powershell
   git clone https://github.com/AngelSL1405/Data_Warehouse_IJCOPI.git
   cd Data_Warehouse_IJCOPI
   ```
2. Se levantó el almacén de datos en PostgreSQL 16 mediante Docker Compose (puerto publicado `5433`):
   ```powershell
   docker compose -f warehouse/compose.yml up -d
   ```
3. Se verificó que el contenedor `data_warehouse_cdmx` estuviera activo (`docker ps`) y se comprobó la carga de las tablas (`fact_consumo_agua` con 70,886 filas, `fact_clima`, `dim_ubicacion`, `dim_tiempo`, `dim_indice_des`, `dim_ubicacion_adyacencia`).
4. Se ejecutó una consulta analítica directa sobre la base `data_warehouse` con `psql`:
   ```sql
   SELECT u.alcaldia, SUM(f.consumo_total) AS total_agua
   FROM fact_consumo_agua f
   JOIN dim_ubicacion u ON f.id_ubicacion = u.id_ubicacion
   JOIN dim_tiempo t ON f.id_tiempo = t.id_tiempo
   WHERE t.bimestre = 2
   GROUP BY u.alcaldia
   ORDER BY total_agua DESC;
   ```
   **Resultado verificado:** 16 filas (una por alcaldía), lideradas por `CUAUHTEMOC` (`6,339,135.50`), `MIGUEL HIDALGO` (`5,008,196.54`), `GUSTAVO A. MADERO` (`4,682,351.10`) y `BENITO JUAREZ` (`4,645,272.84`).

## 3. Errores encontrados y soluciones
1. **Redirección `>` en PowerShell 5.1 generó UTF-16LE:** Al exportar datos reales a CSV desde `psql`, `pandas.read_csv` arrojó `UnicodeDecodeError`. **Solución:** se reemplazó `>` por `| Out-File -Encoding utf8`.
2. **Falta de `matplotlib` en entorno local Python:** Al correr los scripts de análisis apareció `ModuleNotFoundError: No module named 'matplotlib'`. **Solución:** se instalaron dependencias con `py -3 -m pip install numpy pandas matplotlib`.

## 4. Evidencias
- [`evidencias/01_consulta_local_postgresql.png`](evidencias/01_consulta_local_postgresql.png): Ejecución y plan `EXPLAIN (ANALYZE, BUFFERS)` en el contenedor local `data_warehouse_cdmx`.
- [`evidencias/02_ejecucion_local_terminal.png`](evidencias/02_ejecucion_local_terminal.png): Validación en terminal sobre los datos exportados de PostgreSQL.
