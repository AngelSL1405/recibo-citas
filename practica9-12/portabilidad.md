# Ejercicio 2.3: Portabilidad del Esquema (PostgreSQL 16 vs SQLite 3)

Script ejecutable en Python (`sqlite3`): [`pruebas/test_sqlite.py`](pruebas/test_sqlite.py).

| Característica | PostgreSQL 16 (origen) | SQLite 3 (segundo gestor) | Estándar ANSI vs Extensión |
|---|---|---|---|
| Autoincremento | `SERIAL` | `INTEGER PRIMARY KEY AUTOINCREMENT` | Ambas son extensiones (ANSI: `GENERATED AS IDENTITY`). |
| Dominios y `ENUM` | `CREATE DOMAIN`, `CREATE TYPE ... AS ENUM` | `TEXT` + `CHECK (col IN (...))` | `CREATE DOMAIN` es ANSI SQL; `ENUM` es extensión de PostgreSQL. |
| Booleanos | `BOOLEAN` (`TRUE`/`FALSE`) | `INTEGER CHECK (activo IN (0,1))` | `BOOLEAN` es ANSI; SQLite no tiene tipo booleano nativo. |
| Decimales exactos | `NUMERIC(12,2)` | `REAL` / afinidad numérica | `NUMERIC` es ANSI; SQLite almacena flotante IEEE 754 si no se usa entero en centavos. |
| Integridad referencial | Activa por omisión | Requiere `PRAGMA foreign_keys = ON;` por conexión | Extensión de SQLite (si se omite, las FKs no se validan). |
| Fechas con zona | `DATE`, `TIMESTAMPTZ` | `TEXT` en ISO-8601 | `DATE`/`TIMESTAMP` son ANSI; SQLite guarda fechas como texto/entero. |

Las 5 consultas portadas (`WHERE`, `LIKE`, `GROUP BY`, `HAVING` y división con doble `NOT EXISTS`) devolvieron **exactamente las mismas filas** en ambos gestores.
