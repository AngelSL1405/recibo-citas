#!/bin/sh
set -eu

OUT_FILE="${1:-/work/relax/grupo.txt}"
mkdir -p "$(dirname "$OUT_FILE")"

cat << 'HEADER' > "$OUT_FILE"
group: recibo_citas
description: Muestra exportada automáticamente desde PostgreSQL 16 (Prácticas 6-8)

HEADER

export_table() {
  tbl="$1"
  cols="$2"
  sql="$3"
  echo "${tbl} = {" >> "$OUT_FILE"
  echo "  ${cols}" >> "$OUT_FILE"
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -t -A -F "," -c "$sql" | sed 's/^/  /' >> "$OUT_FILE"
  echo "}" >> "$OUT_FILE"
  echo "" >> "$OUT_FILE"
}

export_table "proveedor" "id_proveedor:number, rfc:string, nombre:string, activo:string" \
  "SELECT id_proveedor, '''' || rfc || '''', '''' || replace(nombre,'''','''''') || '''', '''' || activo::text || '''' FROM proveedor ORDER BY id_proveedor LIMIT 15;"

export_table "anden" "id_anden:number, codigo:string, activo:string" \
  "SELECT id_anden, '''' || codigo || '''', '''' || activo::text || '''' FROM anden ORDER BY id_anden LIMIT 15;"

export_table "categoria_material" "id_categoria:number, nombre:string" \
  "SELECT id_categoria, '''' || nombre || '''' FROM categoria_material ORDER BY id_categoria LIMIT 15;"

export_table "material" "id_material:number, sku:string, unidad_medida:string, id_categoria:number" \
  "SELECT id_material, '''' || sku || '''', '''' || unidad_medida::text || '''', id_categoria FROM material ORDER BY id_material LIMIT 15;"

export_table "cita" "id_cita:number, id_proveedor:number, id_anden:number, fecha_programada:string, estado:string, prioridad:string" \
  "SELECT id_cita, id_proveedor, id_anden, '''' || fecha_programada::text || '''', '''' || estado::text || '''', '''' || prioridad || '''' FROM cita ORDER BY id_cita LIMIT 20;"

export_table "cita_material" "id_cita:number, id_material:number, cantidad_programada:number" \
  "SELECT id_cita, id_material, cantidad_programada FROM cita_material ORDER BY id_cita, id_material LIMIT 25;"

export_table "recepcion" "id_cita:number, id_operador:number" \
  "SELECT id_cita, id_operador FROM recepcion ORDER BY id_cita LIMIT 15;"

export_table "recepcion_material" "id_cita:number, id_material:number, cantidad_recibida:number, cantidad_rechazada:number" \
  "SELECT id_cita, id_material, cantidad_recibida, cantidad_rechazada FROM recepcion_material ORDER BY id_cita, id_material LIMIT 20;"

echo "Grupo RelaX regenerado en: $OUT_FILE"
