# Conversión del Modelo EER al Modelo Relacional (`recibo_citas`)

Documento de verificación (Primer Parcial, punto 2) que comprueba que cada elemento del modelo
Entidad-Relación Extendido (EER) está representado en `db/init/01_esquema.sql`.

## 1. Entidades fuertes y catálogos

| Entidad EER | Tabla relacional | Llave primaria (PK) | Llaves candidatas (`UNIQUE`) | Reglas de dominio (`CHECK`) |
|---|---|---|---|---|
| `PROVEEDOR` | `proveedor` | `id_proveedor` | `rfc` | RFC de 12–13 caracteres; correo con formato válido |
| `TRANSPORTISTA` | `transportista` | `id_transportista` | — | Teléfono de 10 a 15 dígitos |
| `ANDEN` | `anden` | `id_anden` | `codigo` | `activo` booleano |
| `CATEGORIA_MATERIAL` | `categoria_material` | `id_categoria` | `nombre` | `NOT NULL` |
| `MATERIAL` | `material` | `id_material` | `sku` | `unidad_medida IN ('PZA','KG','LT','CAJA')` |
| `CITA` | `cita` | `id_cita` | `(id_anden, fecha_programada, hora_inicio)` | `hora_fin > hora_inicio`; `estado` en catálogo |

## 2. Entidades débiles / dependientes de existencia

| Entidad EER | Tabla relacional | PK compuesta / heredada | FK identificadora | Regla garantizada |
|---|---|---|---|---|
| `RECEPCION` (depende 1:0..1 de `CITA`) | `recepcion` | `id_cita` (PK y FK a la vez) | `id_cita → cita(id_cita) ON DELETE CASCADE` | A lo sumo una recepción por cita; `hora_llegada <= inicio_descarga < fin_descarga` |
| `RECEPCION_MATERIAL` (depende de `RECEPCION` y `CITA_MATERIAL`) | `recepcion_material` | `(id_cita, id_material)` | `(id_cita, id_material) → cita_material(id_cita, id_material) ON DELETE CASCADE` | Impide recibir un material que no fue programado en esa cita; cantidades `>= 0` |

## 3. Relaciones M:N

| Relación EER | Tabla puente | PK | FK y acciones | Atributos propios |
|---|---|---|---|---|
| `CITA` — `incluye` (M:N) — `MATERIAL` | `cita_material` | `(id_cita, id_material)` | `id_cita → cita` (`ON DELETE CASCADE`), `id_material → material` (`ON DELETE RESTRICT`) | `cantidad_programada > 0` |

## 4. Jerarquía de especialización (Supertipo y Subtipos)

- **Supertipo:** `usuario(id_usuario PK, nombre, correo UNIQUE, tipo)`.
- **Subtipos:** `programador_cita(id_usuario PK, tipo, turno)` y `operador_anden(id_usuario PK, tipo, id_anden_base FK)`.
- **Tipo de jerarquía:** **Disjunta (`d`) y Total (participación obligatoria)**. Ningún usuario puede ser programador y operador al mismo tiempo, y todo usuario del sistema pertenece a uno de los dos roles.
- **Estrategia de mapeo:** Tabla por supertipo + tabla por cada subtipo (opción 8A de Elmasri & Navathe).
- **Dónde se garantiza cada regla en el DDL (`01_esquema.sql`):**
  1. **Disyunción (`d`):** `usuario` tiene `UNIQUE (id_usuario, tipo)` y `CHECK (tipo IN ('P', 'O'))`. Cada subtabla repite `tipo` con una llave foránea compuesta `FOREIGN KEY (id_usuario, tipo) REFERENCES usuario(id_usuario, tipo)` más `CHECK (tipo = 'P')` en `programador_cita` y `CHECK (tipo = 'O')` en `operador_anden`. Así el SGBD impide físicamente insertar el mismo `id_usuario` en ambas subtablas.
  2. **Integridad de negocio en subtipos:** Solo `programador_cita` puede referenciarse desde `cita.id_programador`, y solo `operador_anden` desde `recepcion.id_operador`.
  3. **Participación total:** Al registrar usuarios en `03_datos.sql` (y en el alta administrativa), el supertipo y su subtipo correspondiente se insertan en la misma transacción.
