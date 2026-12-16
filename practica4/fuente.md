# Ejercicio 1.3: Fuente de Datos del Proyecto Propio (`recibo-citas`)

## 1. Búsqueda de conjuntos de datos públicos realizada

Antes de generar datos sintéticos, se buscó un conjunto de datos abierto que cubriera la operación de **citas de recibo de materiales en andenes de centro de distribución** (con proveedores con RFC, transportistas, horarios de andén, partidas de materiales y tiempos de llegada/descarga/rechazo):

| Repositorio / Portal | Términos de búsqueda empleados | Resultado y motivo de descarte |
|---|---|---|
| **Datos Abiertos de México** (`datos.gob.mx`) | `"recibo de materiales"`, `"citas almacen"`, `"andenes descarga"`, `"proveedores entregas"` | Solo existen padrones contractuales (CompraNet) y licitaciones; no contienen horarios de andén, SKU de almacén ni tiempos de descarga física. |
| **Portal de Datos Abiertos CDMX** (`datos.cdmx.gob.mx`) | `"almacen"`, `"entregas proveedores"`, `"logistica carga"` | Contiene infraestructura vial y catálogos administrativos, no agendas operativas de centros de distribución privados. |
| **INEGI** (`inegi.org.mx`) | `"encuesta transporte carga"`, `"inventarios almacen"` | Publica agregados macroeconómicos y directorios (DENUE), no registros transaccionales de citas ni recepciones. |
| **Kaggle** (`kaggle.com/datasets`) | `"warehouse dock scheduling"`, `"receiving appointments"`, `"material receiving log"` | Los conjuntos de *supply chain* (p. ej. DataCo) modelan pedidos de venta a clientes finales, sin asignaciones de andén, subtipos de empleados ni merma en descarga. |

**Conclusión justificada:** No existe un conjunto público con la estructura operativa interna de un módulo de recibo en andenes (información normalmente confidencial por contratos con proveedores y tiempos internos de planta). Por ello, conforme a la regla del Ejercicio 1.3, se implementó el generador sintético determinista [`poblar/poblar.py`](poblar/poblar.py) con semilla fija (`SEED = 20261215`), declarado explícitamente como **sintético** en el `README.md`.

## 2. Características del conjunto sintético generado

- **Formato:** Generación en memoria serializada a CSV estándar (`RFC 4180`) inyectada por `COPY FROM STDIN` hacia tablas temporales de *staging*.
- **Volumen:** Supera el mínimo de 200 renglones en todas las tablas principales:
  - `proveedor`: **220** registros válidos (+ **2** registros deliberadamente inválidos rechazados en pre-validación).
  - `transportista`: **220** registros.
  - `material`: **250** registros (distribuidos en 10 `categoria_material` y 4 unidades `ENUM`).
  - `usuario`: **240** registros (**120** `programador_cita` + **120** `operador_anden`, respetando ISA disjunta y total).
  - `anden`: **20** andenes físicos (`AND-01`..`AND-20`).
  - `cita`: **600** citas en 4 estados (`COMPLETADA`, `PROGRAMADA`, `EN_ANDEN`, `CANCELADA`) y 4 prioridades.
  - `cita_material`: **1,200** partidas programadas.
  - `recepcion`: **420** descargas físicas completadas.
  - `recepcion_material`: **840** conteos de material recibido/rechazado.

## 3. Correspondencia de campos y limpieza de anomalías

| Campo en fuente sintética | Tabla y columna destino | Transformación / Decisión de calidad |
|---|---|---|
| `rfc` | `proveedor.rfc` | Validado contra `dom_rfc_mx`; el registro `"RFC_CORTO"` se rechaza y registra antes de `COPY`. |
| `correo` | `proveedor.correo` / `usuario.correo` | Validado contra `dom_correo`; `"sin-arroba.mx"` se rechaza y reporta en el resumen. |
| `unidad_medida` | `material.unidad_medida` | Conversión explícita a `unidad_medida_enum`. |
| `estado` | `cita.estado` | Conversión explícita a `estado_cita_enum`. |
| `id_anden_base` | `operador_anden.id_anden_base` | Cadena vacía `""` en CSV convertida a `NULL` (relación opcional `0..1`). |
| `hora_llegada`, `inicio_descarga`, `fin_descarga` | `recepcion.*` | Generados en formato ISO-8601 UTC (`TIMESTAMPTZ`) garantizando `llegada <= inicio < fin`. |
