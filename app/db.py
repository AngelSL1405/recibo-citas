"""Acceso a PostgreSQL. Todas las consultas llevan parámetros (%s / %(nombre)s):
los valores NUNCA se pegan dentro del texto SQL, así no hay inyección SQL.

Las credenciales salen de variables de entorno (archivo .env en el SERVIDOR),
jamás del navegador ni del código.
"""
import os

import psycopg
from psycopg.rows import dict_row

ESTADOS_PERMITIDOS = {"PROGRAMADA", "EN_ANDEN", "COMPLETADA", "CANCELADA"}


def conectar():
    return psycopg.connect(
        host=os.environ.get("DB_HOST", "localhost"),
        port=int(os.environ.get("DB_PORT", "5434")),
        dbname=os.environ.get("DB_NAME", "recibo_citas"),
        user=os.environ.get("DB_USER", "app_web"),
        password=os.environ["DB_PASSWORD"],
        row_factory=dict_row,
        connect_timeout=5,
    )


def catalogos():
    """Listas para llenar los <select> del formulario."""
    consultas = {
        "proveedores": "SELECT id_proveedor AS id, nombre FROM proveedor WHERE activo ORDER BY nombre",
        "transportistas": "SELECT id_transportista AS id, nombre FROM transportista ORDER BY nombre",
        "andenes": "SELECT id_anden AS id, codigo AS nombre FROM anden WHERE activo ORDER BY codigo",
        "programadores": (
            "SELECT u.id_usuario AS id, u.nombre FROM usuario u "
            "JOIN programador_cita p ON p.id_usuario = u.id_usuario ORDER BY u.nombre"
        ),
        "materiales": (
            "SELECT m.id_material AS id, m.sku, m.descripcion, m.unidad_medida, k.nombre AS categoria "
            "FROM material m JOIN categoria_material k ON k.id_categoria = m.id_categoria "
            "ORDER BY m.sku"
        ),
    }
    with conectar() as conn:
        return {nombre: conn.execute(sql).fetchall() for nombre, sql in consultas.items()}


def crear_cita(datos):
    """Inserta la cita y sus materiales en UNA sola transacción.

    Si cualquier INSERT falla, se hace ROLLBACK y no queda nada a medias.
    (Con psycopg, salir del bloque `with` sin error hace COMMIT; con error, ROLLBACK.)
    """
    with conectar() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO cita (id_proveedor, id_transportista, id_anden, id_programador,
                                  fecha_programada, hora_inicio, hora_fin)
                VALUES (%(id_proveedor)s, %(id_transportista)s, %(id_anden)s, %(id_programador)s,
                        %(fecha_programada)s, %(hora_inicio)s, %(hora_fin)s)
                RETURNING id_cita
                """,
                datos,
            )
            id_cita = cur.fetchone()["id_cita"]
            cur.executemany(
                "INSERT INTO cita_material (id_cita, id_material, cantidad_programada) VALUES (%s, %s, %s)",
                [(id_cita, m["id_material"], m["cantidad_programada"]) for m in datos["materiales"]],
            )
    return id_cita


_SELECT_CITA = """
    SELECT c.id_cita, c.fecha_programada, c.hora_inicio, c.hora_fin, c.estado, c.creada_en,
           p.nombre AS proveedor, t.nombre AS transportista, a.codigo AS anden,
           u.nombre AS programador
    FROM cita c
    JOIN proveedor p      ON p.id_proveedor = c.id_proveedor
    JOIN transportista t  ON t.id_transportista = c.id_transportista
    JOIN anden a          ON a.id_anden = c.id_anden
    JOIN usuario u        ON u.id_usuario = c.id_programador
"""


def obtener_cita(id_cita):
    """La cita tal como quedó guardada, con sus materiales. None si no existe."""
    with conectar() as conn:
        cita = conn.execute(_SELECT_CITA + " WHERE c.id_cita = %s", (id_cita,)).fetchone()
        if cita is None:
            return None
        cita["materiales"] = conn.execute(
            """
            SELECT m.sku, m.descripcion, m.unidad_medida, cm.cantidad_programada
            FROM cita_material cm JOIN material m ON m.id_material = cm.id_material
            WHERE cm.id_cita = %s ORDER BY m.sku
            """,
            (id_cita,),
        ).fetchall()
        return cita


def ultimas_citas(limite=15, estado=None):
    """Las citas más recientes por orden de captura, con filtro opcional por estado."""
    with conectar() as conn:
        if estado and estado in ESTADOS_PERMITIDOS:
            return conn.execute(
                _SELECT_CITA + " WHERE c.estado = %s ORDER BY c.id_cita DESC LIMIT %s",
                (estado, limite),
            ).fetchall()
        return conn.execute(
            _SELECT_CITA + " ORDER BY c.id_cita DESC LIMIT %s", (limite,)
        ).fetchall()


def actualizar_estado_cita(id_cita, nuevo_estado):
    """Actualiza solo la columna `estado` (permiso mínimo de app_web)."""
    if nuevo_estado not in ESTADOS_PERMITIDOS:
        raise ValueError("Estado no permitido")
    with conectar() as conn:
        fila = conn.execute(
            "UPDATE cita SET estado = %s WHERE id_cita = %s RETURNING id_cita, estado",
            (nuevo_estado, id_cita),
        ).fetchone()
        return fila


def probar_conexion():
    with conectar() as conn:
        return conn.execute("SELECT 1 AS ok").fetchone()["ok"] == 1
