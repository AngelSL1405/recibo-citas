# Práctica 3: Transformación del Modelo EER al Modelo Relacional (`practica3/`)

- **Integrante:** Angel Ignacio Saavedra Lopez (`@AngelSL1405`, individual) — Boleta `2023630509` — Grupo `3CV4`
- **Proyecto propio:** Sistema de Citas de Recibo de Materiales (`recibo_citas`)
- **Proyecto asignado:** Consumo de agua en la Ciudad de México (`Data_Warehouse_IJCOPI`)
- **Gestor utilizado:** PostgreSQL 16 (contenedores Docker `pg-practica1` / `recibo_citas_db` y `data_warehouse_cdmx`)
- **Issue del cambio de esquema individual:** [`#1 — Detector robusto de anomalías M_g`](https://github.com/AngelSL1405/recibo-citas/issues/1)

## Índice de entregables

| Sección | Archivo |
|---|---|
| **Proyecto propio — Inventario EER** | [`proyecto-propio/inventario-eer.pdf`](proyecto-propio/inventario-eer.pdf) |
| **Proyecto propio — Reglas de transformación y preservación** | [`proyecto-propio/transformacion.pdf`](proyecto-propio/transformacion.pdf) |
| **Proyecto propio — Diccionario de datos (12 tablas)** | [`proyecto-propio/diccionario-de-datos.pdf`](proyecto-propio/diccionario-de-datos.pdf) |
| **Proyecto propio — Diagrama relacional** | [`proyecto-propio/diagrama-relacional.png`](proyecto-propio/diagrama-relacional.png) |
| **Proyecto propio — DDL ejecutable** | [`proyecto-propio/sql/esquema.sql`](proyecto-propio/sql/esquema.sql) |
| **Proyecto propio — Pruebas de rechazo de restricciones** | [`proyecto-propio/sql/pruebas-de-restricciones.sql`](proyecto-propio/sql/pruebas-de-restricciones.sql) |
| **Proyecto asignado — Análisis del esquema real** | [`proyecto-asignado/analisis-del-esquema.pdf`](proyecto-asignado/analisis-del-esquema.pdf) |
| **Proyecto asignado — Comparación EER vs. Relacional** | [`proyecto-asignado/comparacion-eer-relacional.pdf`](proyecto-asignado/comparacion-eer-relacional.pdf) |
| **Cambio individual (Ej. 8) — Script SQL** | [`cambios/cambio-AngelSL1405.sql`](cambios/cambio-AngelSL1405.sql) |
| **Cambio individual (Ej. 8) — Nota técnica y tipos IA** | [`cambios/cambio-AngelSL1405.pdf`](cambios/cambio-AngelSL1405.pdf) |
| **Evidencias de ejecución** | [`evidencias/`](evidencias/) |

## Bibliografía (APA 7.ª edición)
- Connolly, T., & Begg, C. (2015). *Database systems: A practical approach to design, implementation, and management* (6.ª ed.). Pearson.
- Elmasri, R., & Navathe, S. B. (2016). *Fundamentals of database systems* (7.ª ed.). Pearson.
- Iglewicz, B., & Hoaglin, D. C. (1993). *How to detect and handle outliers*. ASQC Quality Press.
- Silberschatz, A., Korth, H. F., & Sudarshan, S. (2020). *Database system concepts* (7.ª ed.). McGraw-Hill Education.

## Declaración de uso de IA generativa
Se utilizó Gemini como apoyo en la redacción técnica, generación de PDFs y revisión de sintaxis SQL; la ejecución en PostgreSQL 16 y captura de evidencias fueron realizadas por el alumno.
