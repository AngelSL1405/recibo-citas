"""Pruebas unitarias para validacion.py (proyecto propio: recibo-citas)."""
import sys
import unittest
from datetime import date, time
from decimal import Decimal
from pathlib import Path

# Permite ejecutar desde la raíz o desde tests/
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "app"))

from validacion import ErrorValidacion, validar_cita


def payload_valido():
    return {
        "id_proveedor": "1",
        "id_transportista": "2",
        "id_anden": "3",
        "id_programador": "1",
        "fecha_programada": "2026-12-15",
        "hora_inicio": "09:00",
        "hora_fin": "10:30",
        "materiales": [
            {"id_material": "1", "cantidad_programada": "100.50"},
            {"id_material": "2", "cantidad_programada": "25"},
        ],
    }


class TestValidacionCita(unittest.TestCase):
    def test_cita_valida(self):
        res = validar_cita(payload_valido())
        self.assertEqual(res["id_proveedor"], 1)
        self.assertEqual(res["fecha_programada"], date(2026, 12, 15))
        self.assertEqual(res["hora_inicio"], time(9, 0))
        self.assertEqual(res["hora_fin"], time(10, 30))
        self.assertEqual(len(res["materiales"]), 2)
        self.assertEqual(res["materiales"][0]["cantidad_programada"], Decimal("100.50"))

    def test_cuerpo_no_dict(self):
        with self.assertRaises(ErrorValidacion) as ctx:
            validar_cita(["no", "es", "objeto"])
        self.assertIn("_general", ctx.exception.errores)

    def test_hora_fin_menor_o_igual_inicio(self):
        datos = payload_valido()
        datos["hora_fin"] = "09:00"
        with self.assertRaises(ErrorValidacion) as ctx:
            validar_cita(datos)
        self.assertIn("hora_fin", ctx.exception.errores)

    def test_sin_materiales(self):
        datos = payload_valido()
        datos["materiales"] = []
        with self.assertRaises(ErrorValidacion) as ctx:
            validar_cita(datos)
        self.assertIn("materiales", ctx.exception.errores)

    def test_material_duplicado(self):
        datos = payload_valido()
        datos["materiales"] = [
            {"id_material": "1", "cantidad_programada": "10"},
            {"id_material": "1", "cantidad_programada": "20"},
        ]
        with self.assertRaises(ErrorValidacion) as ctx:
            validar_cita(datos)
        self.assertIn("No repitas", ctx.exception.errores["materiales"])

    def test_cantidad_negativa_o_cero(self):
        for mala in ["0", "-5", "abc", "NaN"]:
            datos = payload_valido()
            datos["materiales"] = [{"id_material": "1", "cantidad_programada": mala}]
            with self.assertRaises(ErrorValidacion) as ctx:
                validar_cita(datos)
            self.assertIn("materiales", ctx.exception.errores)

    def test_mas_de_dos_decimales(self):
        datos = payload_valido()
        datos["materiales"] = [{"id_material": "1", "cantidad_programada": "10.125"}]
        with self.assertRaises(ErrorValidacion) as ctx:
            validar_cita(datos)
        self.assertIn("dos decimales", ctx.exception.errores["materiales"])

    def test_booleano_rechazado_como_id(self):
        datos = payload_valido()
        datos["id_proveedor"] = True
        with self.assertRaises(ErrorValidacion) as ctx:
            validar_cita(datos)
        self.assertIn("id_proveedor", ctx.exception.errores)


if __name__ == "__main__":
    unittest.main(verbosity=2)
