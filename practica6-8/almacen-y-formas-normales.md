# Ejercicio 1.4: El Almacén Asignado (`Data_Warehouse_IJCOPI`) frente a las Formas Normales

| Dimensión | Forma normal actual | Dependencia transitiva conservada | Qué gana el almacén al conservarla |
|---|---|---|---|
| `dim_ubicacion` | **2FN** (desnormalizada en 3FN a propósito) | `id_ubicacion → colonia → alcaldia` (y atributos geográficos asociados) | Evita un `JOIN` extra por cada consulta agregada por alcaldía sobre los 70,886 hechos de consumo. |
| `dim_tiempo` | **2FN** | `id_tiempo → fecha → mes → bimestre → anio` | Permite agrupar instantáneamente por bimestre, mes o año sin tablas calendario encadenadas (esquema estrella). |
| `dim_indice_des` | **3FN / BCNF** | Ninguna (catálogo pequeño de niveles de índice de desarrollo) | Mantiene consistencia del catálogo de clasificación socioeconómica. |
| `dim_ubicacion_adyacencia` | **3FN / BCNF** | Ninguna (relación pura par de colonias vecinas) | Permite análisis espacial de anomalías vecinas (`M_g`) sin duplicar atributos de colonia. |

## ¿Cuándo conviene desnormalizar y qué vigilar en `recibo-citas`?

Conviene desnormalizar en entornos analíticos **OLAP** de solo lectura (carga por lotes ETL y miles de lecturas agregadas), donde ahorrar `JOIN`s reduce drásticamente la latencia y las tablas de dimensión rara vez cambian. En contraste, en un sistema transaccional **OLTP** como `recibo_citas` (con altas y cambios frecuentes de proveedores, horarios y recepciones), desnormalizar introduciría anomalías de actualización; si en el futuro se requiriera acelerar un tablero gerencial en `recibo_citas`, la solución segura es mantener las tablas base en **BCNF** y crear una **vista materializada** (`MATERIALIZED VIEW`) o columnas derivadas mantenidas por disparadores (`TRIGGER`), nunca sacrificar la normalización de las tablas operativas.
