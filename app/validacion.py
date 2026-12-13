"""Validación de los datos del formulario ANTES de tocar la base de datos.

La base de datos también valida (CHECK, FOREIGN KEY, UNIQUE): esta capa existe
para dar mensajes claros al usuario y para no mandar basura al servidor.
"""
from datetime import date, time
from decimal import Decimal, InvalidOperation

MAX_MATERIALES = 20
CANTIDAD_MAXIMA = Decimal("9999999999.99")  # NUMERIC(12,2)


class ErrorValidacion(Exception):
    def __init__(self, errores):
        super().__init__("datos inválidos")
        self.errores = errores


def _entero_positivo(datos, campo, errores):
    valor = datos.get(campo)
    try:
        if isinstance(valor, bool):
            raise ValueError
        numero = int(valor)
    except (TypeError, ValueError):
        errores[campo] = "Elige una opción."
        return None
    if numero <= 0:
        errores[campo] = "Elige una opción."
        return None
    return numero


def _fecha(datos, campo, errores):
    try:
        return date.fromisoformat(str(datos.get(campo, "")))
    except ValueError:
        errores[campo] = "Fecha inválida (usa AAAA-MM-DD)."
        return None


def _hora(datos, campo, errores):
    try:
        return time.fromisoformat(str(datos.get(campo, "")))
    except ValueError:
        errores[campo] = "Hora inválida (usa HH:MM)."
        return None


def validar_cita(datos):
    """Devuelve un diccionario limpio y con tipos correctos, o lanza ErrorValidacion."""
    if not isinstance(datos, dict):
        raise ErrorValidacion({"_general": "El cuerpo de la petición debe ser un objeto JSON."})

    errores = {}
    limpio = {
        "id_proveedor": _entero_positivo(datos, "id_proveedor", errores),
        "id_transportista": _entero_positivo(datos, "id_transportista", errores),
        "id_anden": _entero_positivo(datos, "id_anden", errores),
        "id_programador": _entero_positivo(datos, "id_programador", errores),
        "fecha_programada": _fecha(datos, "fecha_programada", errores),
        "hora_inicio": _hora(datos, "hora_inicio", errores),
        "hora_fin": _hora(datos, "hora_fin", errores),
    }

    if limpio["hora_inicio"] and limpio["hora_fin"] and limpio["hora_fin"] <= limpio["hora_inicio"]:
        errores["hora_fin"] = "La hora de fin debe ser posterior a la de inicio."

    materiales = datos.get("materiales")
    lineas = []
    if not isinstance(materiales, list) or not materiales:
        errores["materiales"] = "Agrega al menos un material."
    elif len(materiales) > MAX_MATERIALES:
        errores["materiales"] = f"Máximo {MAX_MATERIALES} materiales por cita."
    else:
        vistos = set()
        for i, linea in enumerate(materiales):
            if not isinstance(linea, dict):
                errores["materiales"] = "Material con formato inválido."
                break
            id_material = _entero_positivo(linea, "id_material", {})
            try:
                cantidad = Decimal(str(linea.get("cantidad_programada")))
                if not cantidad.is_finite():
                    raise InvalidOperation
            except InvalidOperation:
                cantidad = None
            if id_material is None:
                errores["materiales"] = f"Material {i + 1}: elige un material."
                break
            if cantidad is None or cantidad <= 0 or cantidad > CANTIDAD_MAXIMA:
                errores["materiales"] = f"Material {i + 1}: la cantidad debe ser mayor que cero."
                break
            if cantidad != cantidad.quantize(Decimal("0.01")):
                errores["materiales"] = f"Material {i + 1}: máximo dos decimales."
                break
            if id_material in vistos:
                errores["materiales"] = "No repitas el mismo material en la cita."
                break
            vistos.add(id_material)
            lineas.append({"id_material": id_material, "cantidad_programada": cantidad})

    if errores:
        raise ErrorValidacion(errores)

    limpio["materiales"] = lineas
    return limpio
