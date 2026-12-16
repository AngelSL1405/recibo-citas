#!/bin/sh
set -eu

echo "=== [1/5] Waiting for PostgreSQL 16 ==="
until pg_isready -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres >/dev/null 2>&1; do
  sleep 1
done

LOG="/work/evidencias/contenedor_p912.txt"
mkdir -p /work/evidencias
: > "$LOG"

rebuild_db() {
  run_num="$1"
  echo "=== [2/5] Resetting database from scratch (Run #${run_num}) ==="
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS ${PGDATABASE} WITH (FORCE);"
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE ${PGDATABASE};"
  for m in /work/migraciones/*.sql; do
    echo ">>> Migration: $(basename "$m")"
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f "$m" >/dev/null
  done
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -c "
    SELECT 'proveedor' AS tabla, COUNT(*) FROM proveedor UNION ALL
    SELECT 'material', COUNT(*) FROM material UNION ALL
    SELECT 'usuario', COUNT(*) FROM usuario UNION ALL
    SELECT 'cita', COUNT(*) FROM cita UNION ALL
    SELECT 'cita_material', COUNT(*) FROM cita_material UNION ALL
    SELECT 'recepcion', COUNT(*) FROM recepcion UNION ALL
    SELECT 'recepcion_material', COUNT(*) FROM recepcion_material;"
}

{
  # Ejercicio 2.1: dos corridas consecutivas desde cero
  rebuild_db 1
  rebuild_db 2

  echo ""
  echo "=== [3/5] Running all 27 SQL queries (Parte 3) ==="
  for q in /work/consultas/*.sql; do
    echo ""
    echo "--- $(basename "$q") ---"
    head -n 1 "$q"
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f "$q"
  done

  echo ""
  echo "=== [4/5] Running batch archive (Ej 2.4) & 100k index benchmark (Ej 3.3) ==="
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f /work/pruebas/01-lote-archivo.sql
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f /work/pruebas/02-rendimiento-100k.sql

  echo ""
  echo "=== [5/5] Running automated tests for views, triggers, SPs & SECURITY DEFINER (Parte 4) ==="
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f /work/pruebas/04-pruebas-p12.sql

  echo ""
  echo "ALL PRACTICAS 9-12 CHECKS PASSED SUCCESSFULLY."
} 2>&1 | tee "$LOG"
