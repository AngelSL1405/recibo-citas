# Practices 9, 10, 11 & 12 — Relational Calculus, SQL, Indexing, Triggers, Stored Procedures & CI

![Database CI](https://github.com/AngelSL1405/recibo-citas/actions/workflows/ci.yml/badge.svg)

## Run Everything with One Command

From the repository root:

```bash
docker compose -f practica9-12/compose.yaml --env-file practica9-12/.env.example up --abort-on-container-exit
```

**What you will see:**
1. PostgreSQL 16 resets and rebuilds `recibo_citas_p912` from scratch **twice in a row** (`DROP DATABASE` + `CREATE DATABASE` + all 6 numbered migrations: schema, domains, seed data, views, triggers, and stored procedures).
2. All **27 SQL queries** (`consultas/01-*.sql` .. `27-*.sql`) run in order, printing their domain question and live output.
3. The batch archiving transaction (`01-lote-archivo.sql`) and 100,000-row `EXPLAIN ANALYZE` index benchmark (`02-rendimiento-100k.sql`) execute live.
4. All automated assertions for views, triggers (`BEFORE`, `AFTER` audit, derived column), stored procedures, and `SECURITY DEFINER` permissions (`04-pruebas-p12.sql`) run and exit `0` only if every check passes.

## Deliverables Index
- [`calculo.md`](calculo.md) — 5 TRC queries (`EXISTS`, `∀` via `NOT EXISTS`), 1 DRC comparison, and 3-language division comparison (RA / TRC / SQL).
- [`portabilidad.md`](portabilidad.md) — PostgreSQL 16 vs SQLite 3 portability analysis (`pruebas/test_sqlite.py`).
- [`consultas.md`](consultas.md) — Index and verification notes for all 27 SQL queries + 3 analytical queries on `Data_Warehouse_IJCOPI`.
- [`cuestionario-21-40.sql`](cuestionario-21-40.sql) — Reference notes and tie-safe SQL templates for `universidad_avanzada` (Práctica 5.1 not available in local archive).
- [`rendimiento.md`](rendimiento.md) — 100,000-row `EXPLAIN ANALYZE` before/after B-Tree index, non-indexable query, and storage cost.
- [`disparadores.md`](disparadores.md) — 3 triggers on `recibo_citas` + `grupos.inscritos` trigger analysis (PostgreSQL vs MySQL cascade behavior).
- [`procedimientos.md`](procedimientos.md) — 2 PL/pgSQL stored procedures, `SECURITY DEFINER` enforcement, and updated permission matrix.
- [`integrantes/AngelSL1405.md`](integrantes/AngelSL1405.md) — Individual 3 queries + trigger explanation by Angel Ignacio Saavedra Lopez (`@AngelSL1405`).
- [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) — Automated GitHub Actions CI pipeline.

## Generative AI Disclosure
Gemini assisted with Markdown documentation, SQL/PLpgSQL templates, Docker Compose orchestration, and CI workflow setup; all live container runs, index measurements, and verification steps were executed by the student.
