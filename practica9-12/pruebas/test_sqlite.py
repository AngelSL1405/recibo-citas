#!/usr/bin/env python3
"""
Práctica 9-12 - Ejercicio 2.3: Prueba de portabilidad en SQLite 3 (segundo gestor).
Ejecuta el esquema adaptado + 5 consultas del dominio y verifica resultados.
"""
import sqlite3

conn = sqlite3.connect(":memory:")
conn.execute("PRAGMA foreign_keys = ON;")

conn.executescript("""
CREATE TABLE proveedor (
    id_proveedor INTEGER PRIMARY KEY AUTOINCREMENT,
    rfc TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL,
    correo TEXT NOT NULL,
    activo INTEGER NOT NULL DEFAULT 1 CHECK (activo IN (0,1))
);
CREATE TABLE categoria_material (
    id_categoria INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL UNIQUE
);
CREATE TABLE material (
    id_material INTEGER PRIMARY KEY AUTOINCREMENT,
    sku TEXT NOT NULL UNIQUE,
    descripcion TEXT NOT NULL,
    unidad_medida TEXT NOT NULL CHECK (unidad_medida IN ('PZA','KG','LT','CAJA')),
    id_categoria INTEGER NOT NULL REFERENCES categoria_material(id_categoria)
);
CREATE TABLE cita (
    id_cita INTEGER PRIMARY KEY AUTOINCREMENT,
    id_proveedor INTEGER NOT NULL REFERENCES proveedor(id_proveedor),
    fecha_programada TEXT NOT NULL,
    estado TEXT NOT NULL DEFAULT 'PROGRAMADA' CHECK (estado IN ('PROGRAMADA','EN_ANDEN','COMPLETADA','CANCELADA'))
);
CREATE TABLE cita_material (
    id_cita INTEGER NOT NULL REFERENCES cita(id_cita) ON DELETE CASCADE,
    id_material INTEGER NOT NULL REFERENCES material(id_material),
    cantidad_programada REAL NOT NULL CHECK (cantidad_programada > 0),
    PRIMARY KEY (id_cita, id_material)
);

INSERT INTO proveedor (rfc, nombre, correo, activo) VALUES
('EMP010101A1A', 'Empaques del Centro S.A.', 'ventas@empaquescentro.mx', 1),
('ACE020202B2B', 'Aceros Industriales MX', 'logistica@acerosmx.com', 1);
INSERT INTO categoria_material (nombre) VALUES ('Empaque'), ('Acero');
INSERT INTO material (sku, descripcion, unidad_medida, id_categoria) VALUES
('EMP-001', 'Caja carton', 'CAJA', 1),
('EMP-002', 'Rollo playo', 'PZA', 1),
('EMP-003', 'Tarima madera', 'PZA', 1),
('ACE-001', 'Perfil PTR', 'PZA', 2);
INSERT INTO cita (id_proveedor, fecha_programada, estado) VALUES
(1, '2026-11-01', 'COMPLETADA'),
(1, '2026-11-02', 'COMPLETADA'),
(2, '2026-11-03', 'PROGRAMADA');
INSERT INTO cita_material VALUES (1,1,100),(1,2,50),(2,3,40),(3,4,80);
""")

tests = [
    ("Q1 - Citas COMPLETADA", "SELECT id_cita, estado FROM cita WHERE estado = 'COMPLETADA' ORDER BY id_cita"),
    ("Q2 - Materiales EMP-%", "SELECT sku, unidad_medida FROM material WHERE sku LIKE 'EMP-%' ORDER BY sku"),
    ("Q3 - Total por categoria", "SELECT cat.nombre, SUM(cm.cantidad_programada) FROM cita_material cm JOIN material m ON m.id_material = cm.id_material JOIN categoria_material cat ON cat.id_categoria = m.id_categoria GROUP BY cat.nombre ORDER BY cat.nombre"),
    ("Q4 - Proveedores >1 cita", "SELECT p.nombre, COUNT(*) FROM proveedor p JOIN cita c ON c.id_proveedor = p.id_proveedor GROUP BY p.nombre HAVING COUNT(*) > 1"),
    ("Q5 - Division (todos Empaque)", """
        SELECT p.id_proveedor, p.nombre FROM proveedor p
        WHERE NOT EXISTS (
            SELECT m.id_material FROM material m JOIN categoria_material cat ON cat.id_categoria = m.id_categoria
            WHERE cat.nombre = 'Empaque' AND NOT EXISTS (
                SELECT 1 FROM cita c JOIN cita_material cm ON cm.id_cita = c.id_cita
                WHERE c.id_proveedor = p.id_proveedor AND cm.id_material = m.id_material
            )
        )
    """),
]

print(f"=== Prueba de portabilidad en SQLite {sqlite3.sqlite_version} ===")
for name, q in tests:
    rows = conn.execute(q).fetchall()
    print(f"{name}: {rows}")
