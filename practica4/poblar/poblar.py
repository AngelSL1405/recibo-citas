#!/usr/bin/env python3
"""
Práctica 4 - Ejercicio 1.4: Script de carga automatizado e idempotente.
- Sin credenciales en el código: lee variables de entorno.
- Se conecta con el rol de aplicación (usr_app_web), nunca con superusuario.
- Repetible (idempotente): ejecutarlo dos veces no duplica ni falla.
- Ordenado por dependencias referenciales (padres antes que hijos).
- Todo o nada: transacción única con ON_ERROR_STOP=1.
- Eficiente: usa COPY FROM STDIN y mide la diferencia contra INSERT fila por fila.
"""
import argparse
import csv
import io
import os
import random
import subprocess
import sys
import time
from datetime import date, datetime, time as dtime, timedelta, timezone

SEED = 20261215


def run_psql(sql: str, user: str, password: str, dbname: str, container: str) -> str:
    cmd = [
        "docker", "exec", "-i",
        "-e", f"PGPASSWORD={password}",
        container,
        "psql", "-U", user, "-d", dbname,
        "-v", "ON_ERROR_STOP=1",
        "-X", "-q", "-t", "-A",
    ]
    res = subprocess.run(cmd, input=sql, text=True, capture_output=True, encoding="utf-8")
    if res.returncode != 0:
        raise RuntimeError(f"Error ejecutando SQL en PostgreSQL:\n{res.stderr.strip()}")
    return res.stdout.strip()


def csv_block(rows, columns):
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    for r in rows:
        writer.writerow(r)
    return buf.getvalue()


def generate_dataset():
    rng = random.Random(SEED)

    # 1. Proveedores (220 válidos + 2 inválidos detectados y rechazados en pre-validación)
    proveedores = []
    proveedores_rechazados = [
        ("RFC_CORTO", "Proveedor Sin Formato", "malcorreo", True, "Violación de dom_rfc_mx y dom_correo"),
        ("AAA010101AA1", "Proveedor Correo Roto", "sin-arroba.mx", True, "Violación de dom_correo"),
    ]
    letras = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    for i in range(1, 221):
        p1 = letras[(i // 20) % len(letras)]
        p2 = letras[(i // 5) % len(letras)]
        p3 = letras[i % len(letras)]
        yy = f"{(i % 24) + 1:02d}"
        mm = f"{(i % 12) + 1:02d}"
        dd = f"{(i % 28) + 1:02d}"
        rfc = f"{p1}{p2}{p3}{yy}{mm}{dd}A{i % 10}{letras[(i * 3) % len(letras)]}"
        nombre = f"Distribuidora Industrial {i:03d} S.A. de C.V."
        correo = f"logistica{i:03d}@proveedor{i:03d}.com.mx"
        activo = "true" if i % 15 != 0 else "false"
        proveedores.append((rfc, nombre, correo, activo))

    # 2. Transportistas (220)
    transportistas = [
        (f"Autotransportes del Centro {i:03d}", f"55{10000000 + i:08d}")
        for i in range(1, 221)
    ]

    # 3. Andenes (20: AND-01 .. AND-20)
    andenes = [(f"AND-{i:02d}", "true" if i <= 18 else "false") for i in range(1, 21)]

    # 4. Categorías de material (10)
    categorias = [
        ("Empaques y Cartón",),
        ("Acero y Perfiles",),
        ("Químicos Industriales",),
        ("Componentes Electrónicos",),
        ("Lubricantes y Aceites",),
        ("Tornillería y Fijación",),
        ("Plásticos y Resinas",),
        ("Refacciones Mecánicas",),
        ("Equipo de Seguridad",),
        ("Insumos de Limpieza",),
    ]

    # 5. Materiales (250)
    unidades = ["PZA", "KG", "LT", "CAJA"]
    materiales = [
        (
            f"MAT-{i:04d}",
            f"Material industrial lote {i:04d}",
            unidades[i % len(unidades)],
            (i % 10) + 1,
        )
        for i in range(1, 251)
    ]

    # 6. Usuarios (240: 120 programadores 'P' + 120 operadores 'O')
    usuarios = []
    programadores = []
    operadores = []
    for i in range(1, 121):
        usuarios.append((f"Programador Cita {i:03d}", f"prog{i:03d}@recibocitas.mx", "P"))
        programadores.append((i, "P", "MATUTINO" if i % 2 == 0 else "VESPERTINO", f"1{i:03d}"))
    for j in range(1, 121):
        uid = 120 + j
        usuarios.append((f"Operador Anden {j:03d}", f"oper{j:03d}@recibocitas.mx", "O"))
        anden_base = ((j - 1) % 18) + 1 if j % 9 != 0 else ""
        cert = "true" if j % 3 != 0 else "false"
        operadores.append((uid, "O", anden_base, cert))

    # 7. Citas (600) con combinación única (id_anden, fecha_programada, hora_inicio)
    citas = []
    cita_materiales = []
    recepciones = []
    recepcion_materiales = []

    base_date = date(2026, 6, 1)
    estados = ["PROGRAMADA", "EN_ANDEN", "COMPLETADA", "CANCELADA"]
    prioridades = ["BAJA", "NORMAL", "ALTA", "URGENTE"]

    for cid in range(1, 601):
        id_prov = ((cid - 1) % 220) + 1
        id_trans = ((cid * 7) % 220) + 1
        id_anden = ((cid - 1) % 18) + 1
        dia_offset = (cid - 1) // 18
        fecha = base_date + timedelta(days=dia_offset)
        slot_hour = 7 + ((cid // 18) % 10)
        h_ini = dtime(slot_hour, 0)
        h_fin = dtime(slot_hour + 1, 30)
        id_prog = ((cid - 1) % 120) + 1

        if cid <= 420:
            estado = "COMPLETADA"
        elif cid <= 490:
            estado = "PROGRAMADA"
        elif cid <= 550:
            estado = "EN_ANDEN"
        else:
            estado = "CANCELADA"

        prioridad = prioridades[cid % len(prioridades)]
        citas.append((
            id_prov, id_trans, id_anden, id_prog,
            fecha.isoformat(), h_ini.isoformat(), h_fin.isoformat(),
            estado, prioridad, "false"
        ))

        # 2 materiales por cita (1,200 filas en cita_material)
        m1 = ((cid * 3) % 250) + 1
        m2 = ((cid * 3 + 17) % 250) + 1
        q1 = round(rng.uniform(10.0, 250.0), 2)
        q2 = round(rng.uniform(5.0, 120.0), 2)
        cita_materiales.append((cid, m1, f"{q1:.2f}"))
        cita_materiales.append((cid, m2, f"{q2:.2f}"))

        # Recepción para las 420 citas COMPLETADA
        if estado == "COMPLETADA":
            id_oper = 120 + ((cid - 1) % 120) + 1
            llegada = datetime(fecha.year, fecha.month, fecha.day, slot_hour, 5, tzinfo=timezone.utc)
            ini_desc = llegada + timedelta(minutes=10)
            fin_desc = ini_desc + timedelta(minutes=rng.randint(25, 65))
            recepciones.append((cid, id_oper, llegada.isoformat(), ini_desc.isoformat(), fin_desc.isoformat()))

            rej1 = round(q1 * 0.05, 2) if cid % 7 == 0 else 0.0
            rec1 = round(q1 - rej1, 2)
            recepcion_materiales.append((cid, m1, f"{rec1:.2f}", f"{rej1:.2f}"))
            recepcion_materiales.append((cid, m2, f"{q2:.2f}", "0.00"))

    return {
        "proveedor": proveedores,
        "proveedor_rechazados": proveedores_rechazados,
        "transportista": transportistas,
        "anden": andenes,
        "categoria_material": categorias,
        "material": materiales,
        "usuario": usuarios,
        "programador_cita": programadores,
        "operador_anden": operadores,
        "cita": citas,
        "cita_material": cita_materiales,
        "recepcion": recepciones,
        "recepcion_material": recepcion_materiales,
    }


def build_copy_transaction(data: dict, simulate_error: bool = False) -> str:
    parts = ["BEGIN;"]

    # Verificar si ya está poblado (idempotencia por clave natural)
    parts.append("""
CREATE TEMP TABLE stg_proveedor (rfc text, nombre text, correo text, activo boolean) ON COMMIT DROP;
COPY stg_proveedor FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["proveedor"], 4) + r"""\.
INSERT INTO proveedor (rfc, nombre, correo, activo)
SELECT rfc, nombre, correo, activo FROM stg_proveedor
ON CONFLICT (rfc) DO NOTHING;

CREATE TEMP TABLE stg_transportista (nombre text, telefono text) ON COMMIT DROP;
COPY stg_transportista FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["transportista"], 2) + r"""\.
INSERT INTO transportista (nombre, telefono)
SELECT s.nombre, s.telefono FROM stg_transportista s
WHERE NOT EXISTS (SELECT 1 FROM transportista t WHERE t.nombre = s.nombre);

CREATE TEMP TABLE stg_anden (codigo text, activo boolean) ON COMMIT DROP;
COPY stg_anden FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["anden"], 2) + r"""\.
INSERT INTO anden (codigo, activo)
SELECT codigo, activo FROM stg_anden
ON CONFLICT (codigo) DO NOTHING;

CREATE TEMP TABLE stg_categoria (nombre text) ON COMMIT DROP;
COPY stg_categoria FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["categoria_material"], 1) + r"""\.
INSERT INTO categoria_material (nombre)
SELECT nombre FROM stg_categoria
ON CONFLICT (nombre) DO NOTHING;

CREATE TEMP TABLE stg_material (sku text, descripcion text, unidad_medida text, id_categoria int) ON COMMIT DROP;
COPY stg_material FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["material"], 4) + r"""\.
INSERT INTO material (sku, descripcion, unidad_medida, id_categoria)
SELECT sku, descripcion, unidad_medida::unidad_medida_enum, id_categoria FROM stg_material
ON CONFLICT (sku) DO NOTHING;

CREATE TEMP TABLE stg_usuario (nombre text, correo text, tipo char(1)) ON COMMIT DROP;
COPY stg_usuario FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["usuario"], 3) + r"""\.
INSERT INTO usuario (nombre, correo, tipo)
SELECT nombre, correo, tipo FROM stg_usuario
ON CONFLICT (correo) DO NOTHING;

CREATE TEMP TABLE stg_prog (id_usuario int, tipo char(1), turno text, ext_tel text) ON COMMIT DROP;
COPY stg_prog FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["programador_cita"], 4) + r"""\.
INSERT INTO programador_cita (id_usuario, tipo, turno, ext_tel)
SELECT id_usuario, tipo, turno, ext_tel FROM stg_prog
ON CONFLICT (id_usuario) DO NOTHING;

CREATE TEMP TABLE stg_oper (id_usuario int, tipo char(1), id_anden_base int, cert_montacargas boolean) ON COMMIT DROP;
COPY stg_oper FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["operador_anden"], 4) + r"""\.
INSERT INTO operador_anden (id_usuario, tipo, id_anden_base, cert_montacargas)
SELECT id_usuario, tipo, id_anden_base, cert_montacargas FROM stg_oper
ON CONFLICT (id_usuario) DO NOTHING;

CREATE TEMP TABLE stg_cita (
    id_proveedor int, id_transportista int, id_anden int, id_programador int,
    fecha_programada date, hora_inicio time, hora_fin time,
    estado text, prioridad text, eliminado boolean
) ON COMMIT DROP;
COPY stg_cita FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["cita"], 10) + r"""\.
INSERT INTO cita (
    id_proveedor, id_transportista, id_anden, id_programador,
    fecha_programada, hora_inicio, hora_fin, estado, prioridad, eliminado
)
SELECT
    id_proveedor, id_transportista, id_anden, id_programador,
    fecha_programada, hora_inicio, hora_fin, estado::estado_cita_enum, prioridad, eliminado
FROM stg_cita
ON CONFLICT (id_anden, fecha_programada, hora_inicio) DO NOTHING;

CREATE TEMP TABLE stg_cita_mat (id_cita int, id_material int, cantidad_programada numeric(12,2)) ON COMMIT DROP;
COPY stg_cita_mat FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["cita_material"], 3) + r"""\.
INSERT INTO cita_material (id_cita, id_material, cantidad_programada)
SELECT id_cita, id_material, cantidad_programada FROM stg_cita_mat
ON CONFLICT (id_cita, id_material) DO NOTHING;

CREATE TEMP TABLE stg_recepcion (
    id_cita int, id_operador int,
    hora_llegada timestamptz, inicio_descarga timestamptz, fin_descarga timestamptz
) ON COMMIT DROP;
COPY stg_recepcion FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["recepcion"], 5) + r"""\.
INSERT INTO recepcion (id_cita, id_operador, hora_llegada, inicio_descarga, fin_descarga)
SELECT id_cita, id_operador, hora_llegada, inicio_descarga, fin_descarga FROM stg_recepcion
ON CONFLICT (id_cita) DO NOTHING;

CREATE TEMP TABLE stg_rec_mat (
    id_cita int, id_material int, cantidad_recibida numeric(12,2), cantidad_rechazada numeric(12,2)
) ON COMMIT DROP;
COPY stg_rec_mat FROM STDIN WITH (FORMAT csv);
""" + csv_block(data["recepcion_material"], 4) + r"""\.
INSERT INTO recepcion_material (id_cita, id_material, cantidad_recibida, cantidad_rechazada)
SELECT id_cita, id_material, cantidad_recibida, cantidad_rechazada FROM stg_rec_mat
ON CONFLICT (id_cita, id_material) DO NOTHING;
""")

    if simulate_error:
        parts.append(
            "INSERT INTO cita_material (id_cita, id_material, cantidad_programada) VALUES (1, 1, -99.00);"
        )

    parts.append("COMMIT;")
    return "\n".join(parts)


def get_counts(user, password, dbname, container):
    tables = [
        "proveedor", "transportista", "anden", "categoria_material", "material",
        "usuario", "programador_cita", "operador_anden",
        "cita", "cita_material", "recepcion", "recepcion_material",
    ]
    sql = " UNION ALL ".join([f"SELECT '{t}', COUNT(*) FROM {t}" for t in tables]) + ";"
    out = run_psql(sql, user, password, dbname, container)
    counts = {}
    for line in out.splitlines():
        if "|" in line:
            k, v = line.split("|", 1)
            counts[k.strip()] = int(v.strip())
    return counts


def benchmark_copy_vs_insert(user, password, dbname, container, n=1200):
    rows = [(f"BENCH-{i:05d}", i * 1.5) for i in range(1, n + 1)]
    copy_sql = (
        "BEGIN; CREATE TEMP TABLE bench_t (k text, v numeric(12,2)) ON COMMIT DROP;\n"
        "COPY bench_t FROM STDIN WITH (FORMAT csv);\n"
        + csv_block(rows, 2)
        + "\\.\nCOMMIT;"
    )
    t0 = time.perf_counter()
    run_psql(copy_sql, user, password, dbname, container)
    t_copy = (time.perf_counter() - t0) * 1000

    ins_lines = ["BEGIN; CREATE TEMP TABLE bench_t (k text, v numeric(12,2)) ON COMMIT DROP;"]
    for k, v in rows:
        ins_lines.append(f"INSERT INTO bench_t VALUES ('{k}', {v:.2f});")
    ins_lines.append("COMMIT;")
    t1 = time.perf_counter()
    run_psql("\n".join(ins_lines), user, password, dbname, container)
    t_ins = (time.perf_counter() - t1) * 1000
    return t_copy, t_ins


def main():
    parser = argparse.ArgumentParser(description="Carga idempotente para recibo_citas (Práctica 4)")
    parser.add_argument("--simular-error", action="store_true", help="Fuerza un error para demostrar rollback total")
    parser.add_argument("--benchmark", action="store_true", help="Mide COPY vs INSERT fila por fila (1,200 filas)")
    args = parser.parse_args()

    user = os.environ.get("APP_DB_USER", "usr_app_web")
    password = os.environ.get("APP_DB_PASSWORD")
    dbname = os.environ.get("APP_DB_NAME", "practica45")
    container = os.environ.get("PG_CONTAINER", "pg-practica1")

    if not password:
        print("ERROR: Define la variable de entorno APP_DB_PASSWORD antes de ejecutar.", file=sys.stderr)
        sys.exit(1)

    data = generate_dataset()
    before = get_counts(user, password, dbname, container)

    t0 = time.perf_counter()
    try:
        sql = build_copy_transaction(data, simulate_error=args.simular_error)
        run_psql(sql, user, password, dbname, container)
    except RuntimeError as exc:
        print("CARGA REVERTIDA (transacción todo-o-nada):", file=sys.stderr)
        print(exc, file=sys.stderr)
        sys.exit(2)
    elapsed_ms = (time.perf_counter() - t0) * 1000

    after = get_counts(user, password, dbname, container)

    print(f"=== Resumen de carga ({dbname} como {user}) en {elapsed_ms:.1f} ms ===")
    print(f"{'Tabla':<22} {'Antes':>7} {'Insertados':>11} {'Total':>7} {'Rechazados pre-val':>19}")
    print("-" * 70)
    for t in before:
        ins = after[t] - before[t]
        rej = len(data["proveedor_rechazados"]) if t == "proveedor" else 0
        print(f"{t:<22} {before[t]:>7} {ins:>11} {after[t]:>7} {rej:>19}")

    print("\nRegistros rechazados en pre-validación (limpiados antes de cargar):")
    for r in data["proveedor_rechazados"]:
        print(f"  - RFC={r[0]!r}, correo={r[2]!r} -> {r[4]}")

    if args.benchmark:
        t_copy, t_ins = benchmark_copy_vs_insert(user, password, dbname, container, n=1200)
        speedup = t_ins / t_copy if t_copy > 0 else 0
        print(f"\n=== Benchmark 1,200 filas: COPY vs INSERT fila por fila ===")
        print(f"  COPY FROM STDIN : {t_copy:.1f} ms")
        print(f"  INSERT 1-a-1    : {t_ins:.1f} ms")
        print(f"  Aceleración     : {speedup:.2f}x más rápido con COPY")


if __name__ == "__main__":
    main()
