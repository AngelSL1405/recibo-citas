# Normalización: de la hoja plana de citas al esquema final

Práctica integrada 6, 7 y 8. Dominio: citas de recibo de materiales en un almacén.

## 1. El punto de partida: la "hoja plana"

Antes de modelar, la información de una cita vivía en una sola hoja, una fila por cada
material que trae la cita:

```
R(id_cita, fecha_programada, hora_inicio, hora_fin, estado,
  id_proveedor, rfc_proveedor, nombre_proveedor, correo_proveedor,
  id_anden, codigo_anden,
  id_material, sku, descripcion_material, unidad_medida,
  id_categoria, nombre_categoria,
  cantidad_programada)
```

Ejemplo de por qué es mala idea. La cita 12 trae dos materiales y se ve así:

| id_cita | fecha | nombre_proveedor | codigo_anden | sku | nombre_categoria | cantidad |
|---|---|---|---|---|---|---|
| 12 | 2026-11-30 | Empaques del Centro | A-01 | EMP-001 | Empaque | 100 |
| 12 | 2026-11-30 | Empaques del Centro | A-01 | EMP-003 | Empaque | 200 |

El nombre del proveedor, el andén y la categoría se repiten en cada fila. Eso produce:

- **Anomalía de actualización:** si el proveedor cambia de correo, hay que corregirlo en cientos
  de filas; si se olvida una, la base se contradice.
- **Anomalía de inserción:** no se puede dar de alta un material nuevo mientras no exista una
  cita que lo traiga.
- **Anomalía de eliminación:** si se borra la única cita de un material, se pierde también su
  descripción y su categoría.

## 2. Dependencias funcionales (DF)

Una DF `X → Y` significa: si dos filas tienen el mismo valor de X, tienen el mismo valor de Y.

| # | Dependencia | Por qué es cierta |
|---|---|---|
| 1 | `id_cita → fecha_programada, hora_inicio, hora_fin, estado, id_proveedor, id_anden` | una cita es un solo evento programado |
| 2 | `id_proveedor → rfc_proveedor, nombre_proveedor, correo_proveedor` | los datos del proveedor no cambian por cita |
| 3 | `rfc_proveedor → id_proveedor` | el RFC es único por proveedor (`UNIQUE`) |
| 4 | `id_anden → codigo_anden` y `codigo_anden → id_anden` | el código identifica al andén (`UNIQUE`) |
| 5 | `id_material → sku, descripcion_material, unidad_medida, id_categoria` | un material tiene una sola ficha |
| 6 | `sku → id_material` | el SKU es único (`UNIQUE`) |
| 7 | `id_categoria → nombre_categoria` y `nombre_categoria → id_categoria` | el nombre de la categoría es único |
| 8 | `{id_cita, id_material} → cantidad_programada` | la cantidad depende de la cita **y** del material |
| 9 | `{id_anden, fecha_programada, hora_inicio} → id_cita` | un andén no tiene dos citas que empiecen a la misma hora (`UNIQUE`) |

**Llave candidata de R:** `{id_cita, id_material}`. Su cierre (todo lo que determina) incluye todos los atributos
(por 1, 2, 4, 5, 7 y 8), y ningún subconjunto propio lo logra: `id_cita` solo no da el material
y `id_material` solo no da la cita. Como R tiene una sola llave candidata, esa es la llave primaria.

## 3. Camino hasta 3FN

### Primera forma normal (1FN)

Todos los atributos deben ser atómicos y sin grupos repetidos. La hoja original anotaba los
materiales de una cita dentro de una sola celda (`EMP-001 x100, EMP-003 x200`). Se corrige con
**una fila por cada par (cita, material)**, que es la forma de R de arriba. R ya está en 1FN.

### Segunda forma normal (2FN)

Debe estar en 1FN y ningún atributo que no sea parte de la llave puede depender de **solo una
parte** de ella. La llave es `{id_cita, id_material}`, y hay dependencias parciales:

- De `id_cita` solamente (DF 1): fecha, horas, estado, proveedor y andén.
- De `id_material` solamente (DF 5): sku, descripción, unidad y categoría.

Solo `cantidad_programada` depende de la llave completa (DF 8). Se descompone R en:

```
cita(id_cita, fecha_programada, hora_inicio, hora_fin, estado, id_proveedor, rfc_proveedor,
     nombre_proveedor, correo_proveedor, id_anden, codigo_anden)
material(id_material, sku, descripcion_material, unidad_medida, id_categoria, nombre_categoria)
cita_material(id_cita, id_material, cantidad_programada)
```

### Tercera forma normal (3FN)

Debe estar en 2FN y ningún atributo que no sea parte de la llave puede depender de otro atributo
que tampoco lo es (dependencia transitiva). Quedan tres:

- En `cita`: `id_cita → id_proveedor → nombre_proveedor, rfc, correo` (DF 1 y 2) y
  `id_cita → id_anden → codigo_anden` (DF 1 y 4).
- En `material`: `id_material → id_categoria → nombre_categoria` (DF 5 y 7).

Se extraen `proveedor`, `anden` y `categoria_material`. Resultado:

```
proveedor(id_proveedor, rfc, nombre, correo)
anden(id_anden, codigo)
categoria_material(id_categoria, nombre)
material(id_material, sku, descripcion, unidad_medida, id_categoria → categoria_material)
cita(id_cita, fecha_programada, hora_inicio, hora_fin, estado,
     id_proveedor → proveedor, id_anden → anden)
cita_material(id_cita → cita, id_material → material, cantidad_programada)
```

Esto coincide con las tablas de `db/init/01_esquema.sql` (el esquema real agrega además
`transportista`, `programador_cita` y las tablas de recepción, que se modelaron directamente
normalizadas). Las anomalías de la sección 1 desaparecen: el correo de un proveedor vive en
**una sola fila**, un material puede existir sin citas y borrar una cita no borra su ficha.

## 4. Comprobación de FNBC (Boyce-Codd)

Una relación está en FNBC si, para **toda** DF no trivial `X → Y` que se cumple en ella,
`X` es una superllave. Se revisa cada relación con sus llaves candidatas:

| Relación | Llaves candidatas | DF no triviales | ¿Todo determinante es superllave? |
|---|---|---|---|
| `proveedor` | `id_proveedor`, `rfc` | `id_proveedor → …`, `rfc → …` | Sí |
| `anden` | `id_anden`, `codigo` | `id_anden → codigo`, `codigo → id_anden` | Sí |
| `categoria_material` | `id_categoria`, `nombre` | `id_categoria → nombre`, `nombre → id_categoria` | Sí |
| `material` | `id_material`, `sku` | `id_material → …`, `sku → …` | Sí |
| `cita` | `id_cita`, `{id_anden, fecha_programada, hora_inicio}` | `id_cita → …`, `{id_anden, fecha, hora_inicio} → …` | Sí |
| `cita_material` | `{id_cita, id_material}` | `{id_cita, id_material} → cantidad_programada` | Sí |

**Conclusión:** todas están en FNBC. En particular, `id_categoria` **no** es determinante en
`material` (determina `nombre_categoria`, pero ese atributo ya no está ahí), y por eso la
descomposición de 3FN no deja ninguna DF con un determinante que no sea superllave.

Un detalle: `proveedor`, `anden`, `categoria_material` y `material` tienen **dos** llaves
candidatas. Se eligió la numérica como primaria (compacta para las llaves foráneas) y la natural
(`rfc`, `codigo`, `nombre`, `sku`) se protege con `UNIQUE`. Si faltara ese `UNIQUE`, la DF
`rfc → id_proveedor` no estaría garantizada por la base.

## 5. Dos decisiones de diseño que no son normalización

- **`recepcion` separada de `cita`.** Cabría en una sola tabla (relación 1:1), pero los datos de
  la recepción (llegada, descarga, cantidades rechazadas) solo existen cuando la cita se completa.
  En una tabla única quedarían nulos en las citas programadas o canceladas. Se separó para evitar
  esos nulos y dejar claro lo programado frente a lo real.
- **`tipo` repetido en las subtablas de `usuario`.** `programador_cita` y `operador_anden` guardan
  `tipo` ('P' u 'O') y su llave foránea es `(id_usuario, tipo)`. Es redundancia a propósito: con
  `CHECK (tipo = 'P')` en una y `CHECK (tipo = 'O')` en la otra, la base impide que un mismo
  usuario sea programador y operador a la vez (jerarquía disjunta). No rompe FNBC porque
  `id_usuario` es la llave de ambas.

## 6. Cómo comprobar una DF con los datos reales

Una DF `X → Y` es falsa si hay un valor de `X` con más de un valor distinto de `Y`. La consulta
debe devolver **cero filas**:

```sql
-- id_proveedor → nombre: ningún proveedor tiene dos nombres
SELECT id_proveedor FROM proveedor GROUP BY id_proveedor HAVING COUNT(DISTINCT nombre) > 1;

-- {id_cita, id_material} → cantidad_programada
SELECT id_cita, id_material FROM cita_material
GROUP BY id_cita, id_material HAVING COUNT(DISTINCT cantidad_programada) > 1;
```

(La llave primaria ya lo garantiza; la consulta sirve para mostrar el método en la exposición.)


---

## Anexo Práctica 6: Pautas informales (Ej. 1.1), Cubierta mínima y Migración 3FN/BCNF (Ej. 1.2–1.3)

### Evaluación de las 12 tablas contra las 4 pautas informales

| Tabla | «Cada fila es...» | Semántica clara | Sin anomalías | Pocos nulos | Sin tuplas espurias |
|---|---|---|---|---|---|
| `proveedor` | Un proveedor registrado con RFC único. | Cumple | Cumple | Cumple (0 nulos) | Cumple |
| `transportista` | Una línea transportista autorizada. | Cumple | Cumple | Cumple | Cumple |
| `anden` | Un andén físico del centro de distribución. | Cumple | Cumple | Cumple | Cumple |
| `categoria_material` | Una familia de clasificación de materiales. | Cumple | Cumple | Cumple | Cumple |
| `material` | Un SKU único perteneciente a una categoría. | Cumple | Cumple | Cumple | Cumple |
| `usuario` | Un empleado interno (`P` o `O`). | Cumple | Cumple | Cumple | Cumple |
| `programador_cita` | El perfil de turno/extensión de un programador. | Cumple | Cumple | `ext_tel` opcional (justificado) | Cumple |
| `operador_anden` | El perfil de montacargas y andén base de un operador. | Cumple | Cumple | `id_anden_base` opcional (justificado) | Cumple |
| `cita` | Una reserva horaria de andén para un proveedor. | Cumple | Cumple | Cumple | Cumple |
| `cita_material` | Una partida programada (cita × material). | Cumple | Cumple | Cumple | Cumple |
| `recepcion` | El registro real de llegada y descarga de una cita. | Cumple | Cumple | Cumple | Cumple |
| `recepcion_material` | El conteo recibido/rechazado de una partida. | Cumple | Cumple | Cumple | Cumple |
| **`hoja_plana_citas` (desnormalizada a propósito)** | Una partida mezclada con datos del proveedor, andén y categoría. | **Falla** (mezcla 6 entidades) | **Falla** (inserción/actualización/borrado) | Cumple | **Riesgo** si se descompone sin llaves |

### Cubierta mínima $F_{min}$ (3 pasos)
1. **Lados derechos simples:** Se descomponen todas las DFs compuestas en atributos individuales (p. ej., `id_proveedor → rfc_proveedor`, `id_proveedor → nombre_proveedor`, `id_proveedor → correo_proveedor`).
2. **Sin atributos sobrantes a la izquierda:** En `{id_cita, id_material} → cantidad_programada`, ni `id_cita+` ni `id_material+` contienen `cantidad_programada`; en `{id_anden, fecha_programada, hora_inicio} → id_cita`, quitar cualquiera de los 3 rompe la unicidad del horario en un andén.
3. **Sin dependencias redundantes:** Se descarta cualquier transitiva como `id_cita → nombre_proveedor` porque ya se deriva por `id_cita → id_proveedor → nombre_proveedor` (comprobado mediante `id_cita+`).

### Migración ejecutable con prueba de reunión sin pérdida
El esquema base ya estaba en **3FN/BCNF**. Conforme al Ejercicio 1.3, se construyó la tabla desnormalizada `hoja_plana_citas` con datos reales y se normalizó mediante [`migraciones/004-normalizacion-hoja-plana.sql`](migraciones/004-normalizacion-hoja-plana.sql), moviendo las filas con `INSERT ... SELECT DISTINCT` y comprobando con doble `EXCEPT` que `faltantes_al_reunir = 0` y `tuplas_espurias = 0`.
