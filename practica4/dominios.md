# Ejercicio 1.1 y 1.2: Tipos de Dato, Dominios y Restricciones de Columna

## 1. Dominios reutilizables (`CREATE DOMAIN`) y tipos enumerados (`ENUM`)

Definidos en [`migraciones/001-dominios.sql`](migraciones/001-dominios.sql):

| Objeto | Definición PostgreSQL | Regla del dominio que centraliza |
|---|---|---|
| `dom_correo` | `VARCHAR(120) CHECK (VALUE ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')` | Todo correo de proveedor o usuario debe tener formato válido sin espacios. |
| `dom_rfc_mx` | `VARCHAR(13) CHECK (VALUE ~ '^[A-Z&Ñ]{3,4}[0-9]{6}[A-Z0-9]{3}$')` | El RFC mexicano tiene 12 caracteres (persona moral) o 13 (persona física). |
| `dom_telefono_mx` | `VARCHAR(15) CHECK (VALUE ~ '^[0-9]{10,15}$')` | El teléfono de contacto contiene solo dígitos (10 a 15). |
| `dom_cantidad_pos` | `NUMERIC(12,2) CHECK (VALUE > 0)` | Las cantidades programadas de material son exactas (nunca `FLOAT`) y estrictamente positivas. |
| `dom_cantidad_no_neg` | `NUMERIC(12,2) CHECK (VALUE >= 0)` | Las cantidades recibidas o rechazadas son exactas y nunca negativas. |
| `unidad_medida_enum` | `ENUM ('PZA', 'KG', 'LT', 'CAJA')` | Catálogo cerrado de unidades de medida autorizadas en almacén. |
| `estado_cita_enum` | `ENUM ('PROGRAMADA', 'EN_ANDEN', 'COMPLETADA', 'CANCELADA')` | Ciclo de vida oficial de una cita de recibo. |

**¿Qué se gana con `CREATE DOMAIN` y `ENUM`?** Si cambia la regla del correo o se agrega una nueva unidad de medida, se modifica en un solo lugar en el catálogo de PostgreSQL, garantizando consistencia entre todas las tablas (`proveedor`, `usuario`, `cita_material`, `recepcion_material`) y evitando errores de escritura en cadenas literales.

## 2. Catálogo de columnas, tipos y restricciones

| Tabla | Columna | Tipo / Dominio | Restricciones | Regla del dominio (1 línea) |
|---|---|---|---|---|
| `proveedor` | `id_proveedor` | `SERIAL` (`INTEGER`) | `PK`, `NOT NULL` | Identificador sustituto entero único del proveedor. |
| `proveedor` | `rfc` | `dom_rfc_mx` | `NOT NULL`, `UNIQUE` | Cada proveedor se identifica fiscalmente por un RFC irrepetible. |
| `proveedor` | `nombre` | `VARCHAR(120)` | `NOT NULL` | Razón social obligatoria para identificar al proveedor. |
| `proveedor` | `correo` | `dom_correo` | `NOT NULL` | Correo de notificaciones de cita en formato válido. |
| `proveedor` | `activo` | `BOOLEAN` | `NOT NULL`, `DEFAULT TRUE` | Todo proveedor nuevo inicia habilitado para recibir citas. |
| `transportista` | `id_transportista` | `SERIAL` | `PK`, `NOT NULL` | Identificador único de la línea transportista. |
| `transportista` | `nombre` | `VARCHAR(120)` | `NOT NULL` | Nombre o razón social del transportista. |
| `transportista` | `telefono` | `dom_telefono_mx` | `NOT NULL` | Teléfono numérico para coordinación en caseta. |
| `anden` | `id_anden` | `SERIAL` | `PK`, `NOT NULL` | Identificador único del andén de descarga. |
| `anden` | `codigo` | `VARCHAR(10)` | `NOT NULL`, `UNIQUE`, `CHECK (^AND-[0-9]{2}$)` | Código físico estandarizado del andén (`AND-01`, etc.). |
| `anden` | `activo` | `BOOLEAN` | `NOT NULL`, `DEFAULT TRUE` | Indica si el andén está disponible para agendar. |
| `categoria_material` | `id_categoria` | `SERIAL` | `PK`, `NOT NULL` | Identificador de la familia de materiales. |
| `categoria_material` | `nombre` | `VARCHAR(80)` | `NOT NULL`, `UNIQUE` | No puede haber dos categorías con el mismo nombre. |
| `material` | `id_material` | `SERIAL` | `PK`, `NOT NULL` | Identificador único del material en catálogo. |
| `material` | `sku` | `VARCHAR(30)` | `NOT NULL`, `UNIQUE`, `CHECK (^[A-Z0-9-]{4,30}$)` | Código SKU irrepetible en formato alfanumérico. |
| `material` | `descripcion` | `VARCHAR(160)` | `NOT NULL` | Descripción operativa obligatoria del producto. |
| `material` | `unidad_medida` | `unidad_medida_enum` | `NOT NULL` | Unidad fija para conteo en recibo (`PZA`, `KG`, `LT`, `CAJA`). |
| `material` | `id_categoria` | `INTEGER` | `NOT NULL`, `FK` | Todo material pertenece exactamente a una categoría (cardinalidad mínima 1). |
| `usuario` | `id_usuario` | `SERIAL` | `PK`, `NOT NULL` | Identificador único del usuario interno. |
| `usuario` | `nombre` | `VARCHAR(120)` | `NOT NULL` | Nombre completo del empleado. |
| `usuario` | `correo` | `dom_correo` | `NOT NULL`, `UNIQUE` | Correo corporativo irrepetible para acceso. |
| `usuario` | `tipo` | `CHAR(1)` | `NOT NULL`, `CHECK (IN ('P','O'))`, `UNIQUE (id_usuario, tipo)` | Discriminador ISA de longitud fija: Programador (`P`) u Operador (`O`). |
| `programador_cita` | `id_usuario` | `INTEGER` | `PK`, `FK (id_usuario, tipo)` | Subtipo ISA; hereda identidad del usuario padre. |
| `programador_cita` | `tipo` | `CHAR(1)` | `NOT NULL`, `DEFAULT 'P'`, `CHECK (tipo = 'P')` | Garantiza disyunción ISA: solo usuarios tipo `P` entran aquí. |
| `programador_cita` | `turno` | `VARCHAR(15)` | `NOT NULL`, `CHECK (IN ('MATUTINO','VESPERTINO'))` | Turno laboral válido del programador. |
| `programador_cita` | `ext_tel` | `VARCHAR(10)` | `NULL` | Extensión telefónica opcional en oficina. |
| `operador_anden` | `id_usuario` | `INTEGER` | `PK`, `FK (id_usuario, tipo)` | Subtipo ISA; hereda identidad del usuario padre. |
| `operador_anden` | `tipo` | `CHAR(1)` | `NOT NULL`, `DEFAULT 'O'`, `CHECK (tipo = 'O')` | Garantiza disyunción ISA: solo usuarios tipo `O` entran aquí. |
| `operador_anden` | `id_anden_base` | `INTEGER` | `NULL`, `FK -> anden` | Andén habitual opcional (cardinalidad mínima 0). |
| `operador_anden` | `cert_montacargas` | `BOOLEAN` | `NOT NULL`, `DEFAULT FALSE` | Certificación de montacargas; por omisión falsa hasta acreditarse. |
| `cita` | `id_cita` | `SERIAL` | `PK`, `NOT NULL` | Folio único de la cita de recibo. |
| `cita` | `id_proveedor` | `INTEGER` | `NOT NULL`, `FK` | Toda cita corresponde a un proveedor existente. |
| `cita` | `id_transportista` | `INTEGER` | `NOT NULL`, `FK` | Toda cita requiere transportista asignado. |
| `cita` | `id_anden` | `INTEGER` | `NOT NULL`, `FK`, `UNIQUE (id_anden, fecha_programada, hora_inicio)` | Un andén no puede tener dos citas en la misma fecha y hora de inicio. |
| `cita` | `id_programador` | `INTEGER` | `NOT NULL`, `FK` | Toda cita es agendada por un programador responsable. |
| `cita` | `fecha_programada` | `DATE` | `NOT NULL`, `CHECK (2024-01-01..2030-12-31)` | Fecha calendario operativa dentro de ventana válida. |
| `cita` | `hora_inicio`, `hora_fin` | `TIME` | `NOT NULL`, `CHECK (hora_fin > hora_inicio)` | La hora de fin debe ser estrictamente posterior al inicio. |
| `cita` | `estado` | `estado_cita_enum` | `NOT NULL`, `DEFAULT 'PROGRAMADA'` | Toda cita nace en estado `PROGRAMADA`. |
| `cita` | `prioridad` | `VARCHAR(10)` | `NOT NULL`, `DEFAULT 'NORMAL'`, `CHECK (IN ('BAJA','NORMAL','ALTA','URGENTE'))` | Nivel de prioridad operativa de descarga. |
| `cita` | `eliminado` | `BOOLEAN` | `NOT NULL`, `DEFAULT FALSE` | Bandera para borrado lógico sin perder auditoría. |
| `cita` | `creada_en` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT NOW()` | Sello de tiempo con zona horaria del momento de creación. |
| `cita_material` | `id_cita`, `id_material` | `INTEGER` | `PK compuesta`, `FK` | Un mismo material no se repite en dos partidas de la misma cita. |
| `cita_material` | `cantidad_programada` | `dom_cantidad_pos` | `NOT NULL` | Cantidad exacta en `NUMERIC(12,2)` (sin error binario de `FLOAT`) mayor a 0. |
| `recepcion` | `id_cita` | `INTEGER` | `PK`, `FK` | Cada cita tiene a lo sumo una recepción física (relación 1:0..1). |
| `recepcion` | `id_operador` | `INTEGER` | `NOT NULL`, `FK` | Operador responsable de la descarga. |
| `recepcion` | `hora_llegada`, `inicio_descarga`, `fin_descarga` | `TIMESTAMPTZ` | `NOT NULL`, `CHECK (hora_llegada <= inicio_descarga AND inicio_descarga < fin_descarga)` | Secuencia cronológica estricta de llegada, inicio y término con zona horaria. |
| `recepcion_material` | `id_cita`, `id_material` | `INTEGER` | `PK compuesta`, `FK` | Solo se registra conteo de materiales programados en esa cita. |
| `recepcion_material` | `cantidad_recibida` | `dom_cantidad_no_neg` | `NOT NULL` | Unidades aceptadas en `NUMERIC(12,2)` >= 0. |
| `recepcion_material` | `cantidad_rechazada` | `dom_cantidad_no_neg` | `NOT NULL`, `DEFAULT 0`, `CHECK (recibida + rechazada > 0)` | Unidades rechazadas >= 0; al menos una de las dos cantidades debe ser > 0. |
