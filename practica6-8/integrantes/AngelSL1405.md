# Trabajo Individual (Prácticas 6–8) — Angel Ignacio Saavedra Lopez (`@AngelSL1405`)

**Grupo:** 3CV4 · **Proyecto:** `recibo-citas`

## 1. Tres consultas propias en Álgebra Relacional y SQL

### Consulta Individual 1 (Reunión externa izquierda `⟕` — operadores con o sin andén base)
- **Pregunta:** ¿Qué operadores de andén están registrados junto con el código de su andén base, conservando a los que aún no tienen andén asignado?
- **Álgebra relacional:**
  $$\pi_{\text{nombre}, \text{cert\_montacargas}, \text{codigo}} \big( (\text{usuario} \bowtie \text{operador\_anden}) \mathbin{\text{⟕}}_{\text{id\_anden\_base}=\text{id\_anden}} \text{anden} \big)$$
- **SQL equivalente:**
```sql
SELECT u.nombre, o.cert_montacargas, a.codigo AS anden_base
FROM operador_anden o
JOIN usuario u ON u.id_usuario = o.id_usuario
LEFT OUTER JOIN anden a ON a.id_anden = o.id_anden_base
ORDER BY u.nombre;
```

### Consulta Individual 2 (División `÷` — operadores que han atendido todos los andenes activos con citas completadas)
- **Pregunta:** ¿Qué operadores han realizado descargas en todos los andenes donde hubo citas con prioridad `URGENTE`?
- **Álgebra relacional:**
  $$A \leftarrow \pi_{\text{id\_operador}, \text{id\_anden}}(\text{recepcion} \bowtie \text{cita})$$
  $$B \leftarrow \pi_{\text{id\_anden}}(\sigma_{\text{prioridad}='URGENTE'}(\text{cita}))$$
  $$R \leftarrow A \div B$$
- **SQL equivalente:**
```sql
SELECT o.id_usuario
FROM operador_anden o
WHERE NOT EXISTS (
    SELECT DISTINCT c.id_anden
    FROM cita c
    WHERE c.prioridad = 'URGENTE'
      AND NOT EXISTS (
          SELECT 1
          FROM recepcion r
          JOIN cita c2 ON c2.id_cita = r.id_cita
          WHERE r.id_operador = o.id_usuario
            AND c2.id_anden = c.id_anden
      )
);
```

### Consulta Individual 3 (Diferencia `−` con agregación — materiales nunca rechazados)
- **Pregunta:** ¿Qué materiales (SKU) han sido recibidos en almacén sin registrar jamás una sola unidad rechazada?
- **Álgebra relacional:**
  $$\pi_{\text{sku}}(\text{material} \bowtie \text{recepcion\_material}) - \pi_{\text{sku}}(\text{material} \bowtie \sigma_{\text{cantidad\_rechazada} > 0}(\text{recepcion\_material}))$$
- **SQL equivalente:**
```sql
SELECT DISTINCT m.sku
FROM material m
JOIN recepcion_material rm ON rm.id_material = m.id_material
EXCEPT
SELECT DISTINCT m.sku
FROM material m
JOIN recepcion_material rm ON rm.id_material = m.id_material
WHERE rm.cantidad_rechazada > 0
ORDER BY sku;
```

## 2. Explicación propia de la descomposición (`hoja_plana_citas` → 3FN/BCNF)

En la tabla desnormalizada `hoja_plana_citas`, la llave candidata es `{id_cita, id_material}`. Sin embargo, atributos como `fecha_programada`, `id_proveedor` y `id_anden` dependen solo de `id_cita` (dependencia parcial → viola **2FN**), mientras que `sku`, `descripcion_material` e `id_categoria` dependen solo de `id_material` (otra dependencia parcial). Al separar `norm_cita`, `norm_material` y `norm_cita_material` se alcanza **2FN**, pero todavía quedan dependencias transitivas: `id_cita → id_proveedor → nombre_proveedor` e `id_material → id_categoria → nombre_categoria` (violan **3FN**). Extrayendo `norm_proveedor`, `norm_anden` y `norm_categoria` cada determinante no trivial pasa a ser superllave (**BCNF**). La descomposición es **sin pérdida** porque en cada paso los atributos comunes entre las tablas resultantes son llave primaria de una de ellas, y se validó empíricamente en `004-normalizacion-hoja-plana.sql` con resultado `0` en ambas diferencias `EXCEPT`.
