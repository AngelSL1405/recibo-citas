#!/bin/sh
set -eu

echo "=== [1/4] Waiting for PostgreSQL 16 at ${PGHOST}:${PGPORT} ==="
until pg_isready -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" >/dev/null 2>&1; do
  sleep 1
done
echo "PostgreSQL is ready."

LOG="/work/evidencias/contenedor_p68.txt"
mkdir -p /work/evidencias
: > "$LOG"

{
  echo "=== [2/4] Applying numbered migrations (including 3FN/BCNF lossless check) ==="
  for m in /work/migraciones/*.sql; do
    echo ">>> Running $(basename "$m")"
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f "$m"
  done

  echo ""
  echo "=== [3/4] Running all 13 Relational Algebra SQL queries ==="
  for q in /work/consultas/*.sql; do
    echo ""
    echo "------------------------------------------------------------"
    echo "FILE: $(basename "$q")"
    grep '^-- ' "$q" || true
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -P pager=off -f "$q"
  done

  echo ""
  echo "=== [4/4] Regenerating RelaX group from live PostgreSQL database ==="
  sh /work/relax/exportar-grupo.sh /work/relax/grupo.txt
  echo "ALL PRACTICAS 6-8 CHECKS COMPLETED SUCCESSFULLY."
} 2>&1 | tee "$LOG"
