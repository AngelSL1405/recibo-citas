# Ejercicios 2.1 y 2.2: Claves Foráneas y Acciones Referenciales

Todas las relaciones del modelo EER de `recibo_citas` quedaron materializadas como claves foráneas explícitas (14 en total, incluyendo los 2 subtipos ISA disjuntos/totales mediante `(id_usuario, tipo)`).

| # | Tabla hija | Columna(s) FK | Tabla padre | Relación EER | ¿Admite NULL? | `ON DELETE` | `ON UPDATE` | Regla del dominio (1 línea) |
|---|---|---|---|---|---|---|---|---|
| 1 | `material` | `id_categoria` | `categoria_material(id_categoria)` | `pertenece_a` (1..1) | No | `RESTRICT` | `CASCADE` | No se borra una categoría que aún clasifica materiales. |
| 2 | `programador_cita` | `(id_usuario, tipo)` | `usuario(id_usuario, tipo)` | ISA disjunta/total | No | `CASCADE` | `CASCADE` | El subtipo no existe sin su registro base en `usuario`. |
| 3 | `operador_anden` | `(id_usuario, tipo)` | `usuario(id_usuario, tipo)` | ISA disjunta/total | No | `CASCADE` | `CASCADE` | El subtipo no existe sin su registro base en `usuario`. |
| 4 | `operador_anden` | `id_anden_base` | `anden(id_anden)` | `opera_en` (0..1) | Sí | `SET NULL` | `CASCADE` | El andén base es opcional; el operador sigue activo si el andén se retira. |
| 5 | `cita` | `id_proveedor` | `proveedor(id_proveedor)` | `solicita` (1..1) | No | `RESTRICT` | `CASCADE` | Impide perder el historial auditable de citas de un proveedor. |
| 6 | `cita` | `id_transportista` | `transportista(id_transportista)` | `traslada` (1..1) | No | `RESTRICT` | `CASCADE` | Preserva el registro de qué transportista realizó cada entrega. |
| 7 | `cita` | `id_anden` | `anden(id_anden)` | `asignada_a` (1..1) | No | `RESTRICT` | `CASCADE` | Un andén con historial de citas no debe eliminarse físicamente. |
| 8 | `cita` | `id_programador` | `programador_cita(id_usuario)` | `programa` (1..1) | No | `RESTRICT` | `CASCADE` | Conserva trazabilidad de quién agendó cada cita. |
| 9 | `cita_material` | `id_cita` | `cita(id_cita)` | N:M `incluye` | No | `CASCADE` | `CASCADE` | Las partidas programadas no tienen sentido sin su cita padre. |
| 10 | `cita_material` | `id_material` | `material(id_material)` | N:M `incluye` | No | `RESTRICT` | `CASCADE` | Impide borrar un SKU referenciado en citas. |
| 11 | `recepcion` | `id_cita` | `cita(id_cita)` | `se_recibe_en` (0..1) | No | `CASCADE` | `CASCADE` | La recepción depende existencialmente de la cita. |
| 12 | `recepcion` | `id_operador` | `operador_anden(id_usuario)` | `atiende` (1..1) | No | `RESTRICT` | `CASCADE` | Protege la responsabilidad operativa del operador de descarga. |
| 13 | `recepcion_material` | `id_cita` | `recepcion(id_cita)` | Detalle de recepción | No | `CASCADE` | `CASCADE` | El conteo recibido desaparece si se elimina la recepción. |
| 14 | `recepcion_material` | `(id_cita, id_material)` | `cita_material(id_cita, id_material)` | Consistencia cita-recibo | No | `CASCADE` | `CASCADE` | Garantiza que solo se reciba material previamente programado en esa cita. |
