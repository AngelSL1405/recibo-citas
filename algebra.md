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
