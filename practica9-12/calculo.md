# Parte 1 (Práctica 9): Cálculo Relacional de Tuplas (TRC) y de Dominios (DRC)

Grupo RelaX cargado: `practica6-8/relax/grupo.txt` (pestaña **TRC**). Todas las expresiones son **seguras** (cada variable libre o ligada pertenece explícitamente a una relación).

## Ejercicio 1.1: Cinco consultas en Cálculo de Tuplas (TRC)

1. **Proveedores activos (selección + proyección):**
   - *TRC (RelaX):* `{ p.id_proveedor, p.nombre | proveedor(p) and p.activo = 'true' }`
   - *SQL:* `SELECT id_proveedor, nombre FROM proveedor WHERE activo = TRUE;`

2. **Citas en estado COMPLETADA (selección simple):**
   - *TRC (RelaX):* `{ c.id_cita, c.fecha_programada | cita(c) and c.estado = 'COMPLETADA' }`
   - *SQL:* `SELECT id_cita, fecha_programada FROM cita WHERE estado = 'COMPLETADA';`

3. **Proveedores que tienen al menos una cita programada (`∃` → `EXISTS`):**
   - *TRC (RelaX):* `{ p.id_proveedor, p.nombre | proveedor(p) and exists c (cita(c) and c.id_proveedor = p.id_proveedor) }`
   - *SQL:* `SELECT p.id_proveedor, p.nombre FROM proveedor p WHERE EXISTS (SELECT 1 FROM cita c WHERE c.id_proveedor = p.id_proveedor);`

4. **Andenes activos que nunca han tenido una cita CANCELADA (`¬∃` → `NOT EXISTS`):**
   - *TRC (RelaX):* `{ a.id_anden, a.codigo | anden(a) and a.activo = 'true' and not exists c (cita(c) and c.id_anden = a.id_anden and c.estado = 'CANCELADA') }`
   - *SQL:* `SELECT a.id_anden, a.codigo FROM anden a WHERE a.activo = TRUE AND NOT EXISTS (SELECT 1 FROM cita c WHERE c.id_anden = a.id_anden AND c.estado = 'CANCELADA');`

5. **Proveedores que han programado TODOS los materiales de la categoría 'Empaque' (`∀` expresado como `¬∃ ... ¬∃`):**
   - *TRC (RelaX):*
     ```
     { p.id_proveedor, p.nombre | proveedor(p) and not exists m (
         material(m) and exists cat (categoria_material(cat) and cat.id_categoria = m.id_categoria and cat.nombre = 'Empaque')
         and not exists c (cita(c) and c.id_proveedor = p.id_proveedor
             and exists cm (cita_material(cm) and cm.id_cita = c.id_cita and cm.id_material = m.id_material))
     ) }
     ```
   - *SQL:* Ver [`consultas/24-correlacionada-todos.sql`](consultas/24-correlacionada-todos.sql) (devuelve exactamente `1 | Empaques del Centro S.A.`).

## Ejercicio 1.2: Cálculo de Dominios (DRC) vs Cálculo de Tuplas (TRC)

Consulta #3 (*Proveedores con al menos una cita*) en **DRC**:
$$\{ \langle id\_p, nom \rangle \mid \exists rfc, cor, act \; (\text{proveedor}(id\_p, rfc, nom, cor, act) \land \exists id\_c, id\_t, id\_a, id\_pr, f, hi, hf, est, pri \; \text{cita}(id\_c, id\_p, id\_t, id\_a, id\_pr, f, hi, hf, est, pri)) \}$$

**Comparación:** En **TRC** solo aparecen 2 variables de tupla (`p` y `c`) y se accede por nombre de atributo (`p.nombre`, `c.id_proveedor`). En **DRC** es obligatorio declarar una variable escalar posicional por cada columna de cada tabla (14 variables en total), lo que vuelve al DRC más verboso y propenso a errores si cambia el orden de columnas; el TRC resulta claramente más legible y cercano a SQL.

## Ejercicio 1.3: Una pregunta en tres lenguajes (División)

**Pregunta:** *¿Qué proveedores han programado todos los materiales de la categoría 'Empaque'?*

- **Álgebra Relacional (procedimental — dice *cómo*):**
  $$\pi_{\text{id\_proveedor}, \text{id\_material}}(\text{cita} \bowtie \text{cita\_material}) \div \pi_{\text{id\_material}}(\sigma_{\text{nombre}='Empaque'}(\text{material} \bowtie \text{categoria\_material}))$$
- **Cálculo de Tuplas TRC (declarativo — dice *qué*):** ver consulta #5 arriba.
- **SQL (declarativo — dice *qué*):** ver [`consultas/24-correlacionada-todos.sql`](consultas/24-correlacionada-todos.sql).

El álgebra relacional fija explícitamente la secuencia de operadores (`⋈`, `σ`, `π`, `÷`), mientras que TRC y SQL especifican la condición lógica que debe satisfacer cada fila resultado y delegan al optimizador del gestor el plan físico de ejecución. Las tres devuelven exactamente la misma fila: `1 | Empaques del Centro S.A.`.
