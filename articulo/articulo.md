# Artículo del proyecto asignado y mejoras propuestas

Proyecto asignado: consumo de agua en la Ciudad de México.

## Referencia (APA 7)

Hurtado Avilés, G., Velázquez Arrieta, E. U., Pulido Morales, O. F., García López, E., Hernández Martínez, C. A., & Zagal Flores, R. E. (2026). *Territorial information retrieval from heterogeneous open data: Extending a water data warehouse from Mexico City to its metropolitan area* [Manuscrito inédito, v3]. Escuela Superior de Cómputo, Instituto Politécnico Nacional. https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx

DOI: no disponible (manuscrito en preparación). El archivo no indica fecha de recepción ni de aceptación; el año 2026 se tomó de las fuentes que el propio manuscrito cita (consultadas hasta octubre de 2026).

Referencia adicional, usada en la mejora 1:

Iglewicz, B., & Hoaglin, D. C. (1993). *How to detect and handle outliers*. ASQC Quality Press.

---

## 1. Resumen del manuscrito

**Problema.** Los datos abiertos de consumo de agua de la Ciudad de México (SACMEX) existen, pero en formatos poco
accesibles y sin herramientas de consulta, lo que limita su uso para decidir con evidencia. El artículo los consolida en un
almacén de datos que se puede consultar por territorio (alcaldía y colonia) y, en esta versión, lo extiende a la zona
metropolitana.

**Datos.**
- Consumo de agua de SACMEX, primer semestre de 2019: 71,102 registros, de los que se cargan 70,886 (216 descartados,
  el 0.30 %, todos por etiqueta territorial "NA"). Cada fila es una manzana en un periodo de facturación y solo hay tres
  bimestres (enero a junio).
- Clima diario (Open-Meteo), que se une por la dimensión de tiempo.
- Extensión metropolitana: 62 archivos verificados, 2.79 millones de filas en 45 tablas y 63 municipios.

**Método.**
1. ETL en cuatro fases (extraer, validar y limpiar, cargar a tablas temporales y poblar dimensiones, poblar hechos) hacia un
   esquema en estrella en PostgreSQL: hechos `fact_consumo_agua` y `fact_clima`; dimensiones `dim_tiempo`,
   `dim_ubicacion` y `dim_indice_des`.
2. Un mapeo declarativo (R2RML) que republica el almacén como grafo de conocimiento RDF; el grafo metropolitano tiene
   91,230 tripletas.
3. Dos publicaciones: una dinámica con la base de datos y una estática (JSON y GeoJSON) que funciona sin servidor.
4. Un módulo de consumo atípico: el puntaje `A_g = |(x_g − μ) / (σ + ε)|` mide cuántas desviaciones estándar se aleja una
   colonia del promedio de las colonias de su alcaldía. Se evalúa inyectando 47 anomalías sintéticas por corrida, en 20
   corridas.

**Resultado principal.** Lo facturado no es lo consumido. Dividido entre la población del Censo 2020, el volumen facturado
equivale a 47.3 litros por habitante al día, cerca del 38 % de los 123 litros que otro estudio reporta para el mismo año. El
ranking cambia al medir por habitante: Cuauhtémoc lidera en total, pero Benito Juárez lidera por habitante (126.5 litros).
Además, el puntaje `A_g` es estructuralmente ciego a las caídas: detecta el 82 % de los picos inyectados y solo el 2 % de las
caídas, y en los datos reales ninguna de las 15 colonias que muestra queda por debajo del promedio de su alcaldía.

**Avance respecto a la versión anterior (ICOKG 2026).** La introducción del manuscrito lista lo que agrega:
- Qué es realmente un valor de consumo: un volumen facturado, no una lectura de medidor (sección 3.4).
- La comparación contra el Censo 2020, que da el consumo por habitante (sección 5.3).
- El análisis de sensibilidad del detector (5.5) y su diagnóstico con datos reales (5.6), que llevan a tres listas separadas:
  exceso, déficit y sin volumen facturado.
- La extensión a 63 municipios, con un mapa cuyas capas son 15 consultas SQL verificadas y un grafo metropolitano (5.7 y 5.8).

---

## 2. Mejora 1: un detector robusto y una evaluación con más de un tipo de datos

| | |
|---|---|
| **Limitación observada** | La evidencia de que el puntaje en logaritmos (`log-A_g`) detecta mejor viene de un solo generador sintético, log-normal por construcción: el manuscrito reconoce que esa ventaja "puede exagerar" el desempeño en anomalías reales (sección 5.5) y la repite como limitación 2 (sección 7.2). Además `A_g` usa media y desviación estándar, que se distorsionan con datos muy sesgados: los totales reales tienen sesgo mediano de 1.98 (sección 5.6). |
| **Qué cambiaría** | (1) Añadir un detector robusto: el puntaje z modificado (Iglewicz y Hoaglin, 1993), `M_g = 0.6745 · |x_g − mediana| / MAD`, calculado por alcaldía sobre el logaritmo del consumo. La mediana y la MAD (mediana de las desviaciones absolutas) casi no se mueven por valores extremos. (2) Repetir el análisis de sensibilidad con dos generadores más: uno de colas pesadas y otro que remuestrea las colonias reales y les aplica las perturbaciones. |
| **Cómo se comprobaría** | Reutilizar `evaluacion-ml/sensibilidad_anomalias.py` (20 semillas) con el detector y los generadores nuevos, y medir precisión promedio (AP) y recuperación de picos y de caídas por separado, comparando por semilla con `comparacion_pareada.py`. En los datos reales, contar cuántas de las 15 primeras colonias quedan por debajo de la mediana de su alcaldía (con `A_g` son 0 de 15). **La mejora funciona si** la recuperación de caídas sube claramente (hoy es 2 %) sin perder picos, y si el orden entre métodos se mantiene en los tres generadores. Si `log-A_g` solo gana con datos log-normales, la sospecha del manuscrito queda confirmada, y eso también es un resultado útil. |

---

## 3. Mejora 2: precalcular el agregado que más tarda

| | |
|---|---|
| **Limitación observada** | La consulta más pesada del tablero, la agregación por colonia y bimestre, tarda 101.3 ms en promedio (p95 125.4 ms), unas cuatro veces más que las demás, porque recorre las 70,886 filas de hechos para agrupar sobre 1,553 ubicaciones (sección 5.9, tabla 7). La versión estática descarga la exportación completa de 3.9 MB y agrega en el navegador: "lo que un servidor calcula una vez lo calcula cada visitante", y la puntuación móvil de Lighthouse es 76. |
| **Qué cambiaría** | Como el semestre está cerrado y la carga ocurre una sola vez, crear una **vista materializada** `mv_consumo_colonia_bimestre` (`id_ubicacion`, `bimestre`, `consumo_total`) con un índice único, refrescada al final del ETL. La consulta lee como máximo 1,553 × 3 = 4,659 filas en lugar de 70,886. La versión estática podría exportar ese agregado en lugar del archivo completo. A cambio, la vista es una copia: si cambian los hechos, hay que refrescarla (`REFRESH MATERIALIZED VIEW`). |
| **Cómo se comprobaría** | **Corrección:** la consulta original y la que lee la vista deben devolver exactamente las mismas filas (`EXCEPT` en ambos sentidos, 0 y 0), y `verificar_mapa.py` debe seguir comparando byte a byte igual. **Rapidez:** repetir el experimento de la tabla 7 (200 ejecuciones tras 10 de calentamiento) y comparar media y p95; mirar el plan con `EXPLAIN (ANALYZE, BUFFERS)` antes y después. **Interfaz:** medir los bytes descargados y la puntuación móvil de Lighthouse antes y después. **La mejora funciona si** las filas son idénticas y la latencia baja claramente (por ejemplo, a menos de la mitad). |

### Prueba rápida en tu propia base (opcional)

El script [`mejora2_vista_materializada.sql`](mejora2_vista_materializada.sql) hace los pasos de arriba sobre el warehouse
que levantaste (70,886 filas): mide la consulta original, crea la vista, mide la consulta nueva y comprueba que las dos dan lo
mismo. Desde PowerShell, en la carpeta del repositorio:

```
Get-Content articulo\mejora2_vista_materializada.sql | docker exec -i data_warehouse_cdmx psql -U postgres -d data_warehouse
```

Anota las dos líneas `Execution Time` (antes y después) y los dos conteos del paso 4, que deben ser 0. Con eso la mejora deja
de ser solo una propuesta y pasa a tener una medición propia. Para dejar el warehouse como estaba:
`docker exec -it data_warehouse_cdmx psql -U postgres -d data_warehouse -c "DROP MATERIALIZED VIEW mv_consumo_colonia_bimestre;"`.

| Medición propia | Antes | Después |
|---|---|---|
| `Execution Time` (ms) | *(pendiente de medir)* | *(pendiente de medir)* |

---

## 4. Guion de 2 minutos

> El artículo parte de un problema: los datos abiertos de consumo de agua de la Ciudad de México existen, pero son difíciles
> de consultar. Los autores los consolidan con un proceso ETL en un almacén de datos en PostgreSQL con esquema en estrella,
> 70,886 registros de tres bimestres de 2019, y lo republican como grafo de conocimiento. En esta versión lo extienden a 63
> municipios de la zona metropolitana.
>
> Su resultado principal es una advertencia: lo que se factura no es lo que se consume. Entre la población del censo, el
> volumen facturado equivale a 47 litros por habitante al día, el 38 % de lo que reporta otro estudio para el mismo año. Y el
> ranking cambia: Cuauhtémoc lidera en total, pero por habitante lidera Benito Juárez. También muestran que su detector de
> consumo atípico casi no ve las caídas: encuentra el 82 % de los picos y solo el 2 % de las caídas.
>
> Frente a la versión anterior agregan qué significa realmente el dato, la comparación por habitante, el análisis del
> detector y la extensión metropolitana.
>
> Mi primera mejora es para el detector. Usa media y desviación estándar, que se distorsionan con datos sesgados, y se probó
> solo con datos sintéticos log-normales. Propongo un puntaje robusto con mediana y MAD, y repetir la prueba con otros tipos
> de datos. Funciona si detecta más caídas sin perder picos y si el orden entre métodos se mantiene.
>
> La segunda es de rendimiento: la consulta por colonia y bimestre tarda 101 milisegundos porque recorre las 70,886 filas.
> Propongo precalcularla con una vista materializada. Lo compruebo viendo que devuelve las mismas filas y comparando
> tiempos con EXPLAIN ANALYZE.
