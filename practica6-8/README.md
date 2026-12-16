# Practices 6, 7 & 8 — Normalization, Relational Algebra & One-Command Container (`recibo-citas`)

## Run Everything with One Command

From the repository root, run:

```bash
docker compose -f practica6-8/compose.yaml --env-file practica6-8/.env.example up --abort-on-container-exit
```

**What you will see:**
1. PostgreSQL 16 boots with a persistent Docker volume (`pgdata_p68`).
2. Numbered migrations (`001-esquema.sql` through `004-normalizacion-hoja-plana.sql`) create the schema, load deterministic data, decompose the purposefully denormalized `hoja_plana_citas` table into 3FN/BCNF tables, and verify lossless join (`faltantes_al_reunir = 0`, `tuplas_espurias = 0`).
3. All 13 Relational Algebra SQL queries (`01-seleccion.sql` through `13-division.sql`) run in order, printing the domain question, relational algebra expression, and live PostgreSQL output.
4. `relax/exportar-grupo.sh` automatically regenerates `relax/grupo.txt` directly from the live database, and saves the full execution log to `evidencias/contenedor_p68.txt`.

## Deliverables Index
- [`normalizacion.md`](normalizacion.md) — Informal guidelines (all 12 tables), FDs, closures, canonical cover $F_{min}$, 3FN/BCNF and lossless join proofs.
- [`almacen-y-formas-normales.md`](almacen-y-formas-normales.md) — Normal forms & intentional denormalization analysis of `Data_Warehouse_IJCOPI`.
- [`algebra.md`](algebra.md) — 13 queries covering $\sigma, \pi, \cup, \cap, -, \times, \bowtie, \bowtie_\theta, \text{⟕}, \gamma, \div$ plus 3 queries from the assigned Data Warehouse.
- [`integrantes/AngelSL1405.md`](integrantes/AngelSL1405.md) — Individual 3 queries (including outer join & division) and decomposition explanation by Angel Ignacio Saavedra Lopez (`@AngelSL1405`).
- [`relax/grupo.txt`](relax/grupo.txt) — Auto-generated RelaX group file.

## Generative AI Disclosure
Gemini assisted with Markdown structuring, Docker Compose orchestration, and SQL script templates; all container runs, normalization verifications, and RelaX checks were executed and verified by the student.
