"""Backend de Citas de recibo de materiales (Flask + PostgreSQL).

Flujo del registro:
  formulario (navegador) --fetch POST /api/citas (JSON)--> Flask valida
  --> psycopg con parámetros --> transacción en PostgreSQL --> respuesta JSON

El navegador nunca ve ni la contraseña ni la dirección de la base de datos.
"""
import logging
from datetime import date, datetime, time
from decimal import Decimal

import psycopg
from dotenv import load_dotenv
from flask import Flask, jsonify, render_template, request
from flask.json.provider import DefaultJSONProvider
from psycopg import errors

import db
from validacion import ErrorValidacion, validar_cita

load_dotenv()  # lee el archivo .env (credenciales) si existe


class ProveedorJSON(DefaultJSONProvider):
    """Convierte fechas, horas y decimales de PostgreSQL a texto JSON."""

    @staticmethod
    def default(o):
        if isinstance(o, datetime):
            return o.isoformat(timespec="seconds")
        if isinstance(o, date):
            return o.isoformat()
        if isinstance(o, time):
            return o.strftime("%H:%M")
        if isinstance(o, Decimal):
            return str(o)
        return DefaultJSONProvider.default(o)


app = Flask(__name__)
app.json = ProveedorJSON(app)
logging.basicConfig(level=logging.INFO)

# Mensajes claros para las reglas de la base de datos que el usuario puede tocar.
MENSAJES_RESTRICCION = {
    "uq_cita_anden_horario": "Ese andén ya tiene una cita que empieza a esa hora.",
    "ck_cita_horario": "La hora de fin debe ser posterior a la de inicio.",
    "ck_cita_material_cant": "La cantidad debe ser mayor que cero.",
    "pk_cita_material": "No repitas el mismo material en la cita.",
    "ck_cita_estado": "El estado elegido no es válido.",
}


@app.after_request
def agregar_cors(resp):
    """Permite consultar la API desde la landing page en GitHub Pages si se requiere."""
    resp.headers["Access-Control-Allow-Origin"] = "*"
    resp.headers["Access-Control-Allow-Headers"] = "Content-Type"
    resp.headers["Access-Control-Allow-Methods"] = "GET, POST, PATCH, OPTIONS"
    return resp


@app.get("/")
def inicio():
    try:
        catalogos = db.catalogos()
    except Exception:
        app.logger.exception("No se pudo leer la base de datos")
        return (
            "<h1>No hay conexión con la base de datos</h1>"
            "<p>Revisa que Docker esté corriendo (<code>docker compose up -d</code>) "
            "y que el archivo <code>.env</code> tenga los datos correctos.</p>",
            503,
        )
    return render_template("index.html", **catalogos)


@app.get("/salud")
def salud():
    try:
        return jsonify(base_de_datos="ok" if db.probar_conexion() else "error")
    except Exception:
        app.logger.exception("Falla de conexión")
        return jsonify(base_de_datos="sin conexión"), 503


@app.post("/api/citas")
def registrar_cita():
    try:
        datos = validar_cita(request.get_json(silent=True))
    except ErrorValidacion as e:
        return jsonify(errores=e.errores), 400

    try:
        id_cita = db.crear_cita(datos)
    except (errors.UniqueViolation, errors.CheckViolation) as e:
        restriccion = e.diag.constraint_name
        mensaje = MENSAJES_RESTRICCION.get(restriccion, "Los datos no cumplen una regla de la base de datos.")
        estado = 409 if isinstance(e, errors.UniqueViolation) else 400
        return jsonify(error=mensaje, restriccion=restriccion), estado
    except errors.ForeignKeyViolation as e:
        return jsonify(error="Alguno de los datos elegidos ya no existe.", restriccion=e.diag.constraint_name), 422
    except psycopg.Error:
        app.logger.exception("Error al guardar la cita")
        return jsonify(error="No se pudo guardar la cita. Intenta de nuevo."), 500

    return jsonify(id_cita=id_cita, cita=db.obtener_cita(id_cita)), 201


@app.get("/api/citas")
def listar_citas():
    estado = request.args.get("estado", "").strip().upper() or None
    return jsonify(citas=db.ultimas_citas(15, estado=estado))


@app.get("/api/citas/<int:id_cita>")
def ver_cita(id_cita):
    cita = db.obtener_cita(id_cita)
    if cita is None:
        return jsonify(error="La cita no existe."), 404
    return jsonify(cita)


@app.patch("/api/citas/<int:id_cita>/estado")
def cambiar_estado_cita(id_cita):
    cuerpo = request.get_json(silent=True) or {}
    nuevo_estado = str(cuerpo.get("estado", "")).strip().upper()
    if nuevo_estado not in db.ESTADOS_PERMITIDOS:
        return jsonify(error="Estado inválido. Usa PROGRAMADA, EN_ANDEN, COMPLETADA o CANCELADA."), 400
    try:
        actualizada = db.actualizar_estado_cita(id_cita, nuevo_estado)
    except psycopg.Error:
        app.logger.exception("Error al actualizar estado")
        return jsonify(error="No se pudo actualizar el estado."), 500
    if actualizada is None:
        return jsonify(error="La cita no existe."), 404
    return jsonify(cita=db.obtener_cita(id_cita))


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5050, debug=False)
