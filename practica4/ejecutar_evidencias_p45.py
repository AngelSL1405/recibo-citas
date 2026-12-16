#!/usr/bin/env python3
"""
Ejecuta paso a paso las migraciones, carga y pruebas reales de Prácticas 4 y 5
en los contenedores locales pg-practica1 y data_warehouse_cdmx, guardando todas
las salidas reales en evidencias/.
"""
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EVID = ROOT / "evidencias"
EVID.mkdir(exist_ok=True)

PG_CONTAINER = os.environ.get("PG_CONTAINER", "pg-practica1")
DW_CONTAINER = os.environ.get("DW_CONTAINER", "data_warehouse_cdmx")
DB = os.environ.get("APP_DB_NAME", "practica45")
APP_PASS = os.environ.get("APP_DB_PASSWORD", "AppWeb2026!")
ANA_PASS = os.environ.get("ANALISTA_DB_PASSWORD", "Analista2026!")
ADM_PASS = os.environ.get("ADMIN_DB_PASSWORD", "AdminBd2026!")


def run_cmd(cmd, stdin_text=None):
    return subprocess.run(cmd, input=stdin_text, text=True, capture_output=True, encoding="utf-8", errors="replace")


def psql_file(container, user, password, db, sql_path, extra_args=None):
    cmd = ["docker", "exec", "-i", "-e", f"PGPASSWORD={password}", container, "psql", "-U", user, "-d", db, "-P", "pager=off"]
    if extra_args:
        cmd.extend(extra_args)
    return run_cmd(cmd, Path(sql_path).read_text(encoding="utf-8"))


def psql_cmd(container, user, password, db, sql):
    cmd = ["docker", "exec", "-i", "-e", f"PGPASSWORD={password}", container, "psql", "-U", user, "-d", db, "-P", "pager=off", "-c", sql]
    return run_cmd(cmd)


def main():
    print("1/7 Creando base limpia practica45 y aplicando esquema.sql + migraciones...")
    psql_cmd(PG_CONTAINER, "postgres", "practica1", "postgres", f"DROP DATABASE IF EXISTS {DB} WITH (FORCE);")
    r = psql_cmd(PG_CONTAINER, "postgres", "practica1", "postgres", f"CREATE DATABASE {DB};")
    assert r.returncode == 0, r.stderr

    for f in [
        (ROOT / "practica3/proyecto-propio/sql/esquema.sql" if (ROOT / "practica3/proyecto-propio/sql/esquema.sql").exists() else ROOT / "practica4/migraciones/000-esquema-base.sql"),
        ROOT / "practica4/migraciones/001-dominios.sql",
        ROOT / "practica4/migraciones/002-referencias.sql",
    ]:
        r = psql_file(PG_CONTAINER, "postgres", "practica1", DB, f, ["-v", "ON_ERROR_STOP=1"])
        assert r.returncode == 0, f"Fallo en {f}:\n{r.stderr}"

    r = psql_file(
        PG_CONTAINER, "postgres", "practica1", DB,
        ROOT / "practica4/migraciones/003-roles.sql",
        ["-v", "ON_ERROR_STOP=1", "-v", f"app_pass={APP_PASS}", "-v", f"analista_pass={ANA_PASS}", "-v", f"admin_pass={ADM_PASS}"],
    )
    assert r.returncode == 0, f"Fallo en 003-roles.sql:\n{r.stderr}"

    print("2/7 Ejecutando poblar.py (1ra corrida con benchmark + 2da corrida idempotente)...")
    env = os.environ.copy()
    env["APP_DB_USER"] = "usr_app_web"
    env["APP_DB_PASSWORD"] = APP_PASS
    env["APP_DB_NAME"] = DB
    env["PG_CONTAINER"] = PG_CONTAINER

    r1 = subprocess.run([sys.executable, str(ROOT / "practica4/poblar/poblar.py"), "--benchmark"], env=env, text=True, capture_output=True, encoding="utf-8")
    assert r1.returncode == 0, r1.stderr
    r2 = subprocess.run([sys.executable, str(ROOT / "practica4/poblar/poblar.py")], env=env, text=True, capture_output=True, encoding="utf-8")
    assert r2.returncode == 0, r2.stderr
    (EVID / "p4_carga_y_benchmark.txt").write_text(
        "=== PRIMERA EJECUCIÓN (con benchmark COPY vs INSERT) ===\n" + r1.stdout +
        "\n=== SEGUNDA EJECUCIÓN (verificación de idempotencia) ===\n" + r2.stdout,
        encoding="utf-8",
    )

    print("3/7 Ejecutando 10 pruebas de dominio (Práctica 4 Ej 1.5)...")
    rd = psql_file(PG_CONTAINER, "usr_app_web", APP_PASS, DB, ROOT / "practica4/sql/pruebas-dominio.sql")
    (EVID / "p4_pruebas_dominio.txt").write_text(rd.stdout + "\n" + rd.stderr, encoding="utf-8")

    print("4/7 Ejecutando pruebas de roles, permisos y REVOKE (Práctica 4 Ej 1.6)...")
    perm_log = []
    checks = [
        ("usr_app_web PERMITIDA", "usr_app_web", APP_PASS, "SELECT COUNT(*) AS citas_visibles FROM cita;"),
        ("usr_app_web DENEGADA (DDL)", "usr_app_web", APP_PASS, "CREATE TABLE no_permitida (id int);"),
        ("usr_analista PERMITIDA", "usr_analista", ANA_PASS, "SELECT COUNT(*) AS proveedores_visibles FROM proveedor;"),
        ("usr_analista DENEGADA (DELETE)", "usr_analista", ANA_PASS, "DELETE FROM proveedor WHERE id_proveedor = 1;"),
        ("usr_admin_bd PERMITIDA (DDL)", "usr_admin_bd", ADM_PASS, "CREATE TABLE tmp_admin_ok (id int); DROP TABLE tmp_admin_ok;"),
        ("REVOKE DELETE a rol_app_web", "postgres", "practica1", "REVOKE DELETE ON proveedor FROM rol_app_web;"),
        ("usr_app_web tras REVOKE", "usr_app_web", APP_PASS, "DELETE FROM proveedor WHERE id_proveedor = -1;"),
        ("Restaurar DELETE a rol_app_web", "postgres", "practica1", "GRANT DELETE ON proveedor TO rol_app_web;"),
    ]
    for title, usr, pwd, sql in checks:
        res = psql_cmd(PG_CONTAINER, usr, pwd, DB, sql)
        perm_log.append(f"--- {title} ---\nSQL: {sql}\nSTDOUT:\n{res.stdout.strip()}\nSTDERR:\n{res.stderr.strip()}\n")
    (EVID / "p4_permisos.txt").write_text("\n".join(perm_log), encoding="utf-8")

    print("5/7 Ejecutando pruebas de dominio e integridad sobre data_warehouse_cdmx...")
    ra1 = psql_file(DW_CONTAINER, "postgres", "postgres", "data_warehouse", ROOT / "practica4/proyecto-asignado/prueba-dominios-asignado.sql")
    (EVID / "p4_asignado_dominios.txt").write_text(ra1.stdout + "\n" + ra1.stderr, encoding="utf-8")
    ra2 = psql_file(DW_CONTAINER, "postgres", "postgres", "data_warehouse", ROOT / "practica5/sql/04-integridad-almacen.sql")
    (EVID / "p5_integridad_almacen.txt").write_text(ra2.stdout + "\n" + ra2.stderr, encoding="utf-8")

    print("6/7 Ejecutando pruebas referenciales y cero huérfanos (Práctica 5 Ej 2.3)...")
    rr1 = psql_file(PG_CONTAINER, "usr_app_web", APP_PASS, DB, ROOT / "practica5/sql/01-pruebas-referenciales.sql")
    rr2 = psql_file(PG_CONTAINER, "usr_app_web", APP_PASS, DB, ROOT / "practica5/sql/02-verificacion-huerfanos.sql")
    (EVID / "p5_pruebas_referenciales.txt").write_text(
        rr1.stdout + "\n" + rr1.stderr + "\n=== VERIFICACIÓN DE HUÉRFANOS ===\n" + rr2.stdout + "\n" + rr2.stderr,
        encoding="utf-8",
    )

    print("7/7 Ejecutando DML/transacciones y experimento individual AngelSL1405...")
    re1 = psql_file(PG_CONTAINER, "usr_app_web", APP_PASS, DB, ROOT / "practica5/sql/03-edicion-y-transacciones.sql")
    (EVID / "p5_edicion_transacciones.txt").write_text(re1.stdout + "\n" + re1.stderr, encoding="utf-8")
    re2 = psql_file(PG_CONTAINER, "postgres", "practica1", DB, ROOT / "practica5/sql/05-experimento-AngelSL1405.sql")
    (EVID / "p5_experimento_AngelSL1405.txt").write_text(re2.stdout + "\n" + re2.stderr, encoding="utf-8")

    print("\nLISTO: todas las evidencias reales quedaron guardadas en evidencias/p4_*.txt y evidencias/p5_*.txt")
    print(r1.stdout)


if __name__ == "__main__":
    main()
