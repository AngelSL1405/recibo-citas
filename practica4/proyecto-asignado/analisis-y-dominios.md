# Ejercicio 1.7: Proyecto Asignado (`Data_Warehouse_IJCOPI`) — Datos y Dominios

## 1. Fuente pública y comparación contra el artículo

- **Fuente:** Datos Abiertos de la Ciudad de México / SACMEX (*Consumo de agua por colonia y bimestre 2019*) y serie meteorológica diaria de Open-Meteo (enero–junio 2019, 181 días).
- **Carga ejecutada en el fork (`https://github.com/AngelSL1405/Data_Warehouse_IJCOPI`):**
  - Archivo crudo SACMEX: **71,102** renglones.
  - Renglones cargados en `fact_consumo_agua`: **70,886** (se excluyeron **216** registros con valor `"NA"` en el consumo total).
  - Dimensiones cargadas: `dim_tiempo` (**181** días, 3 bimestres), `dim_ubicacion` (**1,553** colonias), `dim_indice_des`, `dim_ubicacion_adyacencia` y `fact_clima`.
- **Comparación con el manuscrito del proyecto:** Los totales coinciden con el corte del primer semestre de 2019 descrito en el manuscrito v3 de `Data_Warehouse_IJCOPI`; la única diferencia respecto al archivo crudo son los 216 renglones con `"NA"` descartados en la fase de limpieza ETL.

## 2. Tres restricciones de dominio faltantes y prueba sobre copia real

El esquema original de `fact_consumo_agua` solo declara tipos `NUMERIC` sin `CHECK` de no negatividad ni de coherencia aritmética entre desgloses. En [`prueba-dominios-asignado.sql`](prueba-dominios-asignado.sql) se aplican tres restricciones sobre una copia temporal (`fact_consumo_agua_copia`) con los 70,886 registros reales:

1. **`ck_consumo_total_no_neg`:** Ningún consumo bimestral (`consumo_total`, `consumo_total_dom`, `consumo_total_no_dom`, `consumo_total_mixto`) puede ser negativo (`>= 0`).
2. **`ck_consumo_prom_no_neg`:** Ningún promedio de consumo (`consumo_prom*`) puede ser negativo (`>= 0`).
3. **`ck_consumo_suma_coherente`:** La suma de `consumo_total_dom + consumo_total_no_dom + consumo_total_mixto` debe igualar a `consumo_total` dentro de una tolerancia de redondeo de `<= 0.05` m³.

El resultado de la ejecución real sobre el contenedor `data_warehouse_cdmx` se registra en [`../../evidencias/p4_asignado_dominios.txt`](../../evidencias/p4_asignado_dominios.txt).
