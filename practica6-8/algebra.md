# Parte 2: Álgebra Relacional (`recibo-citas` y `Data_Warehouse_IJCOPI`)

Todas las consultas del proyecto propio están versionadas como scripts ejecutables en [`consultas/01-seleccion.sql`](consultas/01-seleccion.sql) a [`consultas/13-division.sql`](consultas/13-division.sql), ejecutadas automáticamente por el contenedor (`evidencias/contenedor_p68.txt`).

## Cobertura de operadores exigidos (Ejercicio 2.2)

| Operador | Mínimo pedido | Scripts implementados |
|---|---|---|
| Selección $\sigma$ y Proyección $\pi$ | 3 | `01-seleccion.sql`, `02-proyeccion.sql`, `03-seleccion-proyeccion.sql` |
| Unión $\cup$, Intersección $\cap$, Diferencia $-$ | 3 | `04-union.sql`, `05-interseccion.sql`, `06-diferencia.sql` |
| Producto cartesiano $\times$ | 1 | `07-producto-cartesiano.sql` |
| Reunión natural $\bowtie$, theta $\bowtie_\theta$, externa `⟕` | 3 | `08-reunion-natural.sql`, `09-reunion-theta.sql`, `10-reunion-externa.sql` |
| Agregación y agrupación $\gamma$ | 2 | `11-agregacion-sum.sql`, `12-agregacion-count.sql` |
| División $\div$ | 1 | `13-division.sql` |

### Capturas de RelaX (árbol y resultado)
- Proyecto propio (División): [`evidencias/p2_propio_relax_E11.jpg`](evidencias/p2_propio_relax_E11.jpg)
- Proyecto asignado (Consumo de agua CDMX): [`evidencias/p2_asig_relax_Q2.jpg`](evidencias/p2_asig_relax_Q2.jpg)


# Álgebra relacional: ejercicios sobre la base de citas de recibo

Práctica integrada 6, 7 y 8 del proyecto propio. Cada ejercicio trae la pregunta, la expresión
para RelaX, el SQL equivalente y el resultado. Cubren selección, proyección, conjuntos (unión,
intersección y diferencia), producto cartesiano, reuniones, agrupación y división.

## Cómo usarlo

1. Abre RelaX (<https://dbis-uibk.github.io/relax/>), entra al editor de grupos y pega el contenido de
   [`relax/grupo_relax.txt`](relax/grupo_relax.txt). Es una copia de 8 tablas de la base de datos.
2. Pega en el editor de álgebra una de las expresiones de este documento y ejecútala.
3. Corre el SQL equivalente en PostgreSQL (puerto 5434):
   ```
   docker exec -it recibo_citas_db psql -U postgres -d recibo_citas
   ```
4. Compara las filas de RelaX con las de PostgreSQL.

## Leyenda de operadores

| Operador | Palabra clave en RelaX | Equivalente en SQL |
|---|---|---|
| σ selección | `sigma condición (R)` | `WHERE` |
| π proyección | `pi a, b (R)` | columnas del `SELECT DISTINCT` |
| ∪ unión | `R union S` | `UNION` |
| ∩ intersección | `R intersect S` | `INTERSECT` |
| − diferencia | `R - S` | `EXCEPT` |
| × producto | `R cross join S` | `CROSS JOIN` |
| ⋈ reunión natural | `R natural join S` | `JOIN ... ON` por las llaves foráneas |
| γ agrupación | `gamma a; sum(b)->x (R)` | `GROUP BY` con `SUM`, `COUNT` |
| ÷ división | `R / S` | doble `NOT EXISTS` |

RelaX acepta tanto los símbolos (σ, π, ⋈…) como las palabras clave; aquí se usan las palabras clave
porque se copian y pegan sin problemas de codificación.

## Qué contiene el grupo de RelaX

Las tablas conservan los nombres de la base, con tres cambios para que la reunión natural no una por
error columnas que se llaman igual:

- `nombre` se llama `nombre_proveedor`, `nombre_transportista` o `nombre_categoria` según la tabla.
- No se copian las columnas de hora (`hora_inicio`, `hora_fin`) ni `correo` y `activo`, que ningún
  ejercicio usa.
- Las fechas van como tipo `date` y las cantidades como `number`.

RelaX trabaja con **semántica de conjuntos**: no existen filas repetidas. SQL trabaja con bolsas, por eso
las proyecciones del SQL llevan `DISTINCT` (se explica en E2 y E8).

## Estado de la base

Los resultados de este documento se obtuvieron con la base **recién creada (96 citas)**. Las citas que se
registran desde el formulario quedan en estado `PROGRAMADA`, así que **E2, E3, E7 y E10 pueden mostrar
más filas** si ya registraste alguna; los demás ejercicios no cambian. Para volver al estado inicial:

```
docker compose down -v
docker compose up -d
```

## Cómo se comprobó

Cada ejercicio se verificó de dos maneras independientes: el SQL ejecutado en PostgreSQL 16 y la
expresión de álgebra relacional calculada aparte con semántica de conjuntos. En los 11 ejercicios devolvieron
exactamente el mismo conjunto de filas. La ejecución en RelaX debe mostrar lo mismo.

---

## E1. Selección (σ)

**Pregunta:** ¿Qué citas COMPLETADAS se atendieron en el andén 1?

**RelaX**

```
sigma estado = 'COMPLETADA' and id_anden = 1 (cita)
```

**SQL equivalente**

```sql
SELECT id_cita, id_proveedor, id_transportista, id_anden, fecha_programada, estado
FROM cita
WHERE estado = 'COMPLETADA' AND id_anden = 1
ORDER BY id_cita;
```

**Resultado:** 12 filas

| id_cita | id_proveedor | id_transportista | id_anden | fecha_programada | estado |
|---|---|---|---|---|---|
| 2 | 5 | 5 | 1 | 2026-10-01 | COMPLETADA |
| 6 | 7 | 2 | 1 | 2026-10-05 | COMPLETADA |
| 19 | 1 | 5 | 1 | 2026-10-14 | COMPLETADA |
| 26 | 5 | 4 | 1 | 2026-10-16 | COMPLETADA |
| 29 | 1 | 6 | 1 | 2026-10-20 | COMPLETADA |
| 36 | 1 | 3 | 1 | 2026-10-22 | COMPLETADA |
| 37 | 2 | 5 | 1 | 2026-10-23 | COMPLETADA |
| 43 | 6 | 1 | 1 | 2026-10-27 | COMPLETADA |
| 62 | 7 | 4 | 1 | 2026-11-09 | COMPLETADA |
| 63 | 4 | 6 | 1 | 2026-11-09 | COMPLETADA |
| 69 | 6 | 6 | 1 | 2026-11-11 | COMPLETADA |
| 75 | 1 | 5 | 1 | 2026-11-16 | COMPLETADA |

La selección filtra filas y conserva todas las columnas: es el `WHERE`.


## E2. Proyección (π)

**Pregunta:** ¿Qué combinaciones de proveedor y andén se han programado alguna vez?

**RelaX**

```
pi id_proveedor, id_anden (cita)
```

**SQL equivalente**

```sql
SELECT DISTINCT id_proveedor, id_anden
FROM cita
ORDER BY 1, 2;
```

**Resultado:** 38 filas *(puede cambiar si ya registraste citas)*

| id_proveedor | id_anden |
|---|---|
| 1 | 1 |
| 1 | 2 |
| 1 | 3 |
| 1 | 4 |
| 1 | 5 |
| 2 | 1 |
| 2 | 2 |
| 2 | 3 |
| … | … |

La proyección elige columnas y **elimina duplicados** (semántica de conjuntos). Por eso el SQL lleva `DISTINCT`: sin él habría una fila por cita.


## E3. Unión (∪)

**Pregunta:** ¿Qué proveedores tienen alguna cita CANCELADA o alguna PROGRAMADA?

**RelaX**

```
(pi id_proveedor (sigma estado = 'CANCELADA' (cita))) union (pi id_proveedor (sigma estado = 'PROGRAMADA' (cita)))
```

**SQL equivalente**

```sql
SELECT id_proveedor FROM cita WHERE estado = 'CANCELADA'
UNION
SELECT id_proveedor FROM cita WHERE estado = 'PROGRAMADA'
ORDER BY 1;
```

**Resultado:** 7 filas *(puede cambiar si ya registraste citas)*

| id_proveedor |
|---|
| 1 |
| 2 |
| 3 |
| 4 |
| 5 |
| 6 |
| 7 |

Los dos operandos deben tener el mismo esquema (aquí, una sola columna `id_proveedor`).


## E4. Intersección (∩)

**Pregunta:** ¿Qué proveedores tienen citas CANCELADAS y también COMPLETADAS?

**RelaX**

```
(pi id_proveedor (sigma estado = 'CANCELADA' (cita))) intersect (pi id_proveedor (sigma estado = 'COMPLETADA' (cita)))
```

**SQL equivalente**

```sql
SELECT id_proveedor FROM cita WHERE estado = 'CANCELADA'
INTERSECT
SELECT id_proveedor FROM cita WHERE estado = 'COMPLETADA'
ORDER BY 1;
```

**Resultado:** 6 filas

| id_proveedor |
|---|
| 1 |
| 2 |
| 3 |
| 4 |
| 5 |
| 7 |


## E5. Diferencia (−)

**Pregunta:** ¿Qué proveedores nunca han tenido una cita cancelada?

**RelaX**

```
(pi id_proveedor (proveedor)) - (pi id_proveedor (sigma estado = 'CANCELADA' (cita)))
```

**SQL equivalente**

```sql
SELECT id_proveedor FROM proveedor
EXCEPT
SELECT id_proveedor FROM cita WHERE estado = 'CANCELADA'
ORDER BY 1;
```

**Resultado:** 2 filas

| id_proveedor |
|---|
| 6 |
| 8 |

Incluye al proveedor inactivo (sin citas), que es parte de la diferencia por no aparecer entre los cancelados.


## E6. Producto cartesiano (×)

**Pregunta:** ¿Cuáles son todas las combinaciones posibles de andén y transportista?

**RelaX**

```
pi codigo, nombre_transportista (anden cross join transportista)
```

**SQL equivalente**

```sql
SELECT DISTINCT a.codigo, t.nombre AS nombre_transportista
FROM anden a CROSS JOIN transportista t
ORDER BY 1, 2;
```

**Resultado:** 36 filas

| codigo | nombre_transportista |
|---|---|
| A-01 | Autotransportes del Centro |
| A-01 | Carga Express MX |
| A-01 | Fletes Mexicanos |
| A-01 | Logistica Azteca |
| A-01 | Transportes Rapidos del Bajio |
| A-01 | Traslados Anahuac |
| A-02 | Autotransportes del Centro |
| A-02 | Carga Express MX |
| … | … |

Cada fila de una tabla se empareja con **todas** las de la otra: 6 × 6 = 36. Una reunión es un producto seguido de una selección (E7).


## E7. Reunión natural (⋈), tres tablas

**Pregunta:** ¿Cuál es la fecha, el proveedor y el andén de cada cita PROGRAMADA?

**RelaX**

```
pi id_cita, fecha_programada, nombre_proveedor, codigo ((sigma estado = 'PROGRAMADA' (cita)) natural join proveedor natural join anden)
```

**SQL equivalente**

```sql
SELECT c.id_cita, c.fecha_programada, p.nombre AS nombre_proveedor, a.codigo
FROM cita c
JOIN proveedor p ON p.id_proveedor = c.id_proveedor
JOIN anden a ON a.id_anden = c.id_anden
WHERE c.estado = 'PROGRAMADA'
ORDER BY c.id_cita;
```

**Resultado:** 12 filas *(puede cambiar si ya registraste citas)*

| id_cita | fecha_programada | nombre_proveedor | codigo |
|---|---|---|---|
| 85 | 2026-11-26 | Empaques del Centro | A-03 |
| 86 | 2026-11-27 | Quimicos del Valle | A-05 |
| 87 | 2026-11-27 | Refaccionaria Industrial MX | A-05 |
| 88 | 2026-11-30 | Quimicos del Valle | A-05 |
| 89 | 2026-11-30 | Refaccionaria Industrial MX | A-01 |
| 90 | 2026-12-02 | Metales y Aleaciones | A-03 |
| 91 | 2026-12-03 | Distribuidora Anahuac | A-04 |
| 92 | 2026-12-03 | Distribuidora Anahuac | A-01 |
| 93 | 2026-12-03 | Empaques del Centro | A-04 |
| 94 | 2026-12-04 | Aceros Tenochtitlan | A-05 |
| 95 | 2026-12-04 | Metales y Aleaciones | A-01 |
| 96 | 2026-12-04 | Plasticos Aztlan | A-02 |

La reunión natural empareja por las columnas que se llaman igual (`id_proveedor`, `id_anden`): equivale al `JOIN ... ON` con llaves foráneas.


## E8. Reunión de cuatro tablas con selección

**Pregunta:** ¿Qué materiales rechazó el almacén, de qué proveedor y cuánto?

**RelaX**

```
pi nombre_proveedor, sku, cantidad_rechazada (sigma cantidad_rechazada > 0 (recepcion_material natural join cita natural join proveedor natural join material))
```

**SQL equivalente**

```sql
SELECT DISTINCT p.nombre AS nombre_proveedor, m.sku, r.cantidad_rechazada
FROM recepcion_material r
JOIN cita c ON c.id_cita = r.id_cita
JOIN proveedor p ON p.id_proveedor = c.id_proveedor
JOIN material m ON m.id_material = r.id_material
WHERE r.cantidad_rechazada > 0
ORDER BY 1, 2, 3;
```

**Resultado:** 34 filas

| nombre_proveedor | sku | cantidad_rechazada |
|---|---|---|
| Aceros Tenochtitlan | MPR-002 | 3.00 |
| Aceros Tenochtitlan | MPR-004 | 20.00 |
| Distribuidora Anahuac | EMP-001 | 7.50 |
| Distribuidora Anahuac | EMP-001 | 15.00 |
| Distribuidora Anahuac | EMP-003 | 5.00 |
| Distribuidora Anahuac | EMP-003 | 12.00 |
| Distribuidora Anahuac | EMP-004 | 5.00 |
| Distribuidora Anahuac | EMP-004 | 15.00 |
| … | … | … |

Otra vez `DISTINCT`: si el mismo proveedor rechazó la misma cantidad del mismo material en dos citas, el álgebra (conjuntos) las junta en una sola fila.


## E9. Agrupación (γ) con SUM

**Pregunta:** ¿Cuánto material recibió y cuánto rechazó el almacén de cada proveedor?

**RelaX**

```
gamma nombre_proveedor; sum(cantidad_recibida)->recibido, sum(cantidad_rechazada)->rechazado (proveedor natural join cita natural join recepcion_material)
```

**SQL equivalente**

```sql
SELECT p.nombre AS nombre_proveedor,
       SUM(r.cantidad_recibida) AS recibido,
       SUM(r.cantidad_rechazada) AS rechazado
FROM proveedor p
JOIN cita c ON c.id_proveedor = p.id_proveedor
JOIN recepcion_material r ON r.id_cita = c.id_cita
GROUP BY p.nombre
ORDER BY 1;
```

**Resultado:** 7 filas

| nombre_proveedor | recibido | rechazado |
|---|---|---|
| Aceros Tenochtitlan | 2017.00 | 23.00 |
| Distribuidora Anahuac | 3966.00 | 134.00 |
| Empaques del Centro | 4371.50 | 128.50 |
| Metales y Aleaciones | 1832.50 | 77.50 |
| Plasticos Aztlan | 2724.00 | 26.00 |
| Quimicos del Valle | 2112.00 | 38.00 |
| Refaccionaria Industrial MX | 3920.50 | 149.50 |

Antes de agrupar **no** se proyecta: con semántica de conjuntos, quitar columnas podría fusionar filas iguales y alterar la suma.


## E10. Agrupación (γ) con COUNT

**Pregunta:** ¿Cuántas citas hay en cada estado?

**RelaX**

```
gamma estado; count(*)->citas (cita)
```

**SQL equivalente**

```sql
SELECT estado, COUNT(*) AS citas
FROM cita
GROUP BY estado
ORDER BY 1;
```

**Resultado:** 3 filas *(puede cambiar si ya registraste citas)*

| estado | citas |
|---|---|
| CANCELADA | 9 |
| COMPLETADA | 75 |
| PROGRAMADA | 12 |


## E11. División (÷): la consulta representativa

**Pregunta:** ¿Qué proveedores han entregado (con recepción registrada) **todos** los materiales de la categoría Empaque?

**RelaX**

```
pi nombre_proveedor (((pi id_proveedor, id_material (cita natural join recepcion_material)) / (pi id_material (sigma nombre_categoria = 'Empaque' (material natural join categoria_material)))) natural join proveedor)
```

**SQL equivalente**

```sql
SELECT p.nombre AS nombre_proveedor
FROM proveedor p
WHERE NOT EXISTS (
    SELECT 1
    FROM material m
    JOIN categoria_material k ON k.id_categoria = m.id_categoria
    WHERE k.nombre = 'Empaque'
      AND NOT EXISTS (
          SELECT 1
          FROM cita c
          JOIN recepcion_material r ON r.id_cita = c.id_cita
          WHERE c.id_proveedor = p.id_proveedor
            AND r.id_material = m.id_material))
ORDER BY 1;
```

**Resultado:** 1 fila

| nombre_proveedor |
|---|
| Empaques del Centro |

Dividendo: pares (proveedor, material) con recepción. Divisor: los materiales de Empaque. El cociente son los proveedores emparejados con **todos** los del divisor. En SQL no existe operador de división: se escribe con doble `NOT EXISTS` ("no hay ningún material de Empaque que el proveedor no haya entregado").


### Comparación RelaX contra SQL (consulta representativa)

| | RelaX (esperado) | PostgreSQL |
|---|---|---|
| Filas | 1 | 1 |
| `nombre_proveedor` | Empaques del Centro | Empaques del Centro |

Las dos expresiones dicen lo mismo con palabras distintas: la división dice "proveedores emparejados con
todos los materiales de Empaque" y el `NOT EXISTS` doble dice "no existe un material de Empaque que el
proveedor no haya entregado".

Esta consulta usa solo recepciones, así que su resultado **no cambia** al registrar citas nuevas desde
el formulario.

Captura de la ejecución en RelaX: `evidencia/relax_E11.png` *(pendiente de agregar después de ejecutarla)*.

---

## Cobertura

| Tema pedido | Ejercicios |
|---|---|
| Selección | E1, E7, E8 |
| Proyección | E2, E7, E8 |
| Conjuntos | E3 (unión), E4 (intersección), E5 (diferencia) |
| Producto cartesiano | E6 |
| Reuniones | E7 (3 tablas), E8 (4 tablas), E9, E11 |
| Agrupación | E9, E10 |
| División | E11 |


## Ejercicio 2.3: Álgebra del proyecto asignado (`Data_Warehouse_IJCOPI`)

# Proyecto asignado: tres consultas del warehouse de agua (CDMX)

Base: PostgreSQL 16 en Docker (`data_warehouse_cdmx`, puerto 5433, base `data_warehouse`).
Esquema en estrella: hechos `fact_consumo_agua` (70,886 filas) y `fact_clima`;
dimensiones `dim_tiempo` (181 días de 2019, enero a junio), `dim_ubicacion`, `dim_indice_des`
y `dim_ubicacion_adyacencia`.

Notación: σ selección, π proyección, ⨝ reunión, γ agrupación.
Los árboles se leen de abajo hacia arriba: las tablas son las hojas y la expresión termina en la raíz.

---

## Q1. Selección y proyección

**Pregunta:** ¿qué días hubo una temperatura máxima de 28 °C o más, y de cuánto fue?

**Álgebra relacional**

```
π id_tiempo, temp_maxima ( σ temp_maxima >= 28 ( fact_clima ) )
```

**Árbol de operadores**

```
π id_tiempo, temp_maxima        <- raíz
        |
σ temp_maxima >= 28             <- operador principal
        |
   fact_clima                   <- hoja
```

**Operador principal:** la selección (σ), que descarta las filas que no cumplen el umbral.

**SQL equivalente**

```sql
SELECT id_tiempo, temp_maxima
FROM fact_clima
WHERE temp_maxima >= 28;
```

**Resultado:** 47 filas. Las 8 más altas:

| id_tiempo | temp_maxima |
|---|---|
| 156 | 31.7 |
| 79 | 31.6 |
| 102 | 30.8 |
| 145 | 30.5 |
| 137 | 30.4 |
| 52 | 30.4 |
| 159 | 30.0 |
| 136 | 29.9 |

**Verificación:** `SELECT COUNT(*) FROM fact_clima WHERE temp_maxima >= 28;` devuelve 47,
igual a los días de calor por bimestre de Q3 (3 + 25 + 19).

---

## Q2. Reunión de tres tablas

**Pregunta:** ¿cuánta agua se facturó por alcaldía en el bimestre 2?

**Álgebra relacional**

```
γ alcaldia; SUM(consumo_total) → total_agua (
  π alcaldia, consumo_total (
    σ bimestre = 2 (
      ( fact_consumo_agua ⨝ dim_ubicacion ) ⨝ dim_tiempo ) ) )
```

Las reuniones son naturales por `id_ubicacion` e `id_tiempo`.

**Árbol de operadores**

```
γ alcaldia; SUM(consumo_total)
        |
π alcaldia, consumo_total
        |
σ bimestre = 2
        |
⨝ (id_tiempo)                    <- operador principal
   /            \
⨝ (id_ubicacion)  dim_tiempo
   /        \
fact_consumo_agua  dim_ubicacion
```

**Operador principal:** la reunión (⨝) de las tres tablas. La agrupación solo resume al final.

**SQL equivalente**

```sql
SELECT u.alcaldia, SUM(f.consumo_total) AS total_agua
FROM fact_consumo_agua f
JOIN dim_ubicacion u ON f.id_ubicacion = u.id_ubicacion
JOIN dim_tiempo t ON f.id_tiempo = t.id_tiempo
WHERE t.bimestre = 2
GROUP BY u.alcaldia
ORDER BY total_agua DESC;
```

**Resultado:** 16 filas, una por alcaldía.

| alcaldia | total_agua |
|---|---|
| CUAUHTEMOC | 6,339,135.50 |
| MIGUEL HIDALGO | 5,008,196.54 |
| GUSTAVO A. MADERO | 4,682,351.10 |
| BENITO JUAREZ | 4,645,272.84 |
| ALVARO OBREGON | 3,382,510.95 |
| AZCAPOTZALCO | 3,145,963.98 |
| IZTAPALAPA | 2,839,631.76 |
| COYOACAN | 2,679,713.92 |
| VENUSTIANO CARRANZA | 2,434,000.08 |
| IZTACALCO | 2,126,746.66 |
| TLALPAN | 1,719,464.92 |
| CUAJIMALPA DE MORELOS | 1,040,060.00 |
| XOCHIMILCO | 706,822.13 |
| LA MAGDALENA CONTRERAS | 437,824.13 |
| TLAHUAC | 282,601.84 |
| MILPA ALTA | 49,284.61 |

**Verificación:** la suma de las 16 alcaldías es 41,519,580.96, igual al `total_agua`
del bimestre 2 en Q3.

---

## Q3. Consulta del proyecto: consumo de agua frente a clima por bimestre

Archivo original: `warehouse/scripts/consulta.sql`.

**Pregunta:** ¿cómo se comparan el consumo de agua y la temperatura en cada bimestre?

**Álgebra relacional** (modela el núcleo: `total_agua` y `temp_promedio`)

```
A = γ anio, bimestre; SUM(consumo_total) → total_agua ( fact_consumo_agua ⨝ dim_tiempo )
C = γ anio, bimestre; AVG(temp_promedio) → temp_promedio ( fact_clima ⨝ dim_tiempo )

π anio, bimestre, total_agua, temp_promedio ( A ⨝ C )
```

**Árbol de operadores**

```
π anio, bimestre, total_agua, temp_promedio
                 |
     ⨝ (anio, bimestre)                    <- operador principal
        /                  \
γ anio,bimestre; SUM     γ anio,bimestre; AVG
        |                          |
   ⨝ (id_tiempo)             ⨝ (id_tiempo)
    /        \                /        \
fact_consumo_agua dim_tiempo  fact_clima dim_tiempo
```

**Operador principal:** la reunión (⨝) de las dos agrupaciones por año y bimestre.

**SQL equivalente:** el del archivo `consulta.sql`, que además calcula
`dias_ola_calor` (máxima ≥ 28), `dias_frio` (mínima ≤ 10) y `total_lluvia`.

```sql
WITH ClimaBimestral AS (
    SELECT t.anio, t.bimestre,
        ROUND(AVG(fc.temp_promedio), 2) AS temp_promedio,
        COUNT(CASE WHEN fc.temp_maxima >= 28 THEN 1 END) AS dias_ola_calor,
        COUNT(CASE WHEN fc.temp_minima <= 10 THEN 1 END) AS dias_frio,
        SUM(fc.lluvia_total) AS total_lluvia
    FROM fact_clima fc
    JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
    GROUP BY t.anio, t.bimestre
),
AguaBimestral AS (
    SELECT t.anio, t.bimestre, SUM(fca.consumo_total) AS total_agua
    FROM fact_consumo_agua fca
    JOIN dim_tiempo t ON fca.id_tiempo = t.id_tiempo
    GROUP BY t.anio, t.bimestre
)
SELECT a.anio, a.bimestre, a.total_agua,
       c.temp_promedio, c.dias_ola_calor, c.dias_frio, c.total_lluvia
FROM AguaBimestral a
JOIN ClimaBimestral c ON a.anio = c.anio AND a.bimestre = c.bimestre
ORDER BY a.anio, a.bimestre;
```

**Resultado**

| anio | bimestre | total_agua | temp_promedio | dias_ola_calor | dias_frio | total_lluvia |
|---|---|---|---|---|---|---|
| 2019 | 1 | 37,663,466.692 | 15.50 | 3 | 45 | 13.50 |
| 2019 | 2 | 41,519,580.96 | 18.88 | 25 | 16 | 45.00 |
| 2019 | 3 | 41,174,097.68 | 19.46 | 19 | 2 | 186.60 |

---

## Cobertura pedida

- Selección: Q1 (σ).
- Proyección: Q1 y Q2 (π).
- Reunión: Q2 y Q3 (⨝).
- Agrupación: Q2 y Q3 (γ).
