-- =====================================================================
-- Práctica 6 - Ejercicio 1.3: Normalización de tabla desnormalizada a propósito
-- (hoja_plana_citas -> tablas 3FN/BCNF) migrando datos existentes sin pérdida.
-- =====================================================================
BEGIN;

-- 1. Construir la tabla desnormalizada con datos reales del dominio
DROP TABLE IF EXISTS norm_cita_material, norm_cita, norm_material, norm_categoria, norm_anden, norm_proveedor, hoja_plana_citas CASCADE;

CREATE TABLE hoja_plana_citas AS
SELECT
    c.id_cita, c.fecha_programada, c.hora_inicio, c.hora_fin, c.estado::text AS estado,
    p.id_proveedor, p.rfc AS rfc_proveedor, p.nombre AS nombre_proveedor, p.correo AS correo_proveedor,
    a.id_anden, a.codigo AS codigo_anden,
    m.id_material, m.sku, m.descripcion AS descripcion_material, m.unidad_medida::text AS unidad_medida,
    cat.id_categoria, cat.nombre AS nombre_categoria,
    cm.cantidad_programada
FROM cita c
JOIN proveedor p ON p.id_proveedor = c.id_proveedor
JOIN anden a ON a.id_anden = c.id_anden
JOIN cita_material cm ON cm.id_cita = c.id_cita
JOIN material m ON m.id_material = cm.id_material
JOIN categoria_material cat ON cat.id_categoria = m.id_categoria;

-- 2. Descomposición a 3FN/BCNF migrando los renglones existentes (sin recarga manual)
CREATE TABLE norm_proveedor (
    id_proveedor INTEGER PRIMARY KEY,
    rfc VARCHAR(13) NOT NULL UNIQUE,
    nombre VARCHAR(120) NOT NULL,
    correo VARCHAR(120) NOT NULL
);
INSERT INTO norm_proveedor
SELECT DISTINCT id_proveedor, rfc_proveedor, nombre_proveedor, correo_proveedor FROM hoja_plana_citas;

CREATE TABLE norm_anden (
    id_anden INTEGER PRIMARY KEY,
    codigo VARCHAR(10) NOT NULL UNIQUE
);
INSERT INTO norm_anden
SELECT DISTINCT id_anden, codigo_anden FROM hoja_plana_citas;

CREATE TABLE norm_categoria (
    id_categoria INTEGER PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE
);
INSERT INTO norm_categoria
SELECT DISTINCT id_categoria, nombre_categoria FROM hoja_plana_citas;

CREATE TABLE norm_material (
    id_material INTEGER PRIMARY KEY,
    sku VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(160) NOT NULL,
    unidad_medida VARCHAR(10) NOT NULL,
    id_categoria INTEGER NOT NULL REFERENCES norm_categoria(id_categoria)
);
INSERT INTO norm_material
SELECT DISTINCT id_material, sku, descripcion_material, unidad_medida, id_categoria FROM hoja_plana_citas;

CREATE TABLE norm_cita (
    id_cita INTEGER PRIMARY KEY,
    fecha_programada DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    estado VARCHAR(15) NOT NULL,
    id_proveedor INTEGER NOT NULL REFERENCES norm_proveedor(id_proveedor),
    id_anden INTEGER NOT NULL REFERENCES norm_anden(id_anden),
    UNIQUE (id_anden, fecha_programada, hora_inicio)
);
INSERT INTO norm_cita
SELECT DISTINCT id_cita, fecha_programada, hora_inicio, hora_fin, estado, id_proveedor, id_anden FROM hoja_plana_citas;

CREATE TABLE norm_cita_material (
    id_cita INTEGER NOT NULL REFERENCES norm_cita(id_cita),
    id_material INTEGER NOT NULL REFERENCES norm_material(id_material),
    cantidad_programada NUMERIC(12,2) NOT NULL,
    PRIMARY KEY (id_cita, id_material)
);
INSERT INTO norm_cita_material
SELECT id_cita, id_material, cantidad_programada FROM hoja_plana_citas;

COMMIT;

-- 3. Comprobación automática de reunión sin pérdida (ambas diferencias deben dar 0)
SELECT
    (SELECT COUNT(*) FROM (
        SELECT * FROM hoja_plana_citas
        EXCEPT
        SELECT
            c.id_cita, c.fecha_programada, c.hora_inicio, c.hora_fin, c.estado,
            p.id_proveedor, p.rfc, p.nombre, p.correo,
            a.id_anden, a.codigo,
            m.id_material, m.sku, m.descripcion, m.unidad_medida,
            cat.id_categoria, cat.nombre,
            cm.cantidad_programada
        FROM norm_cita c
        JOIN norm_proveedor p ON p.id_proveedor = c.id_proveedor
        JOIN norm_anden a ON a.id_anden = c.id_anden
        JOIN norm_cita_material cm ON cm.id_cita = c.id_cita
        JOIN norm_material m ON m.id_material = cm.id_material
        JOIN norm_categoria cat ON cat.id_categoria = m.id_categoria
    ) diff1) AS faltantes_al_reunir,
    (SELECT COUNT(*) FROM (
        SELECT
            c.id_cita, c.fecha_programada, c.hora_inicio, c.hora_fin, c.estado,
            p.id_proveedor, p.rfc, p.nombre, p.correo,
            a.id_anden, a.codigo,
            m.id_material, m.sku, m.descripcion, m.unidad_medida,
            cat.id_categoria, cat.nombre,
            cm.cantidad_programada
        FROM norm_cita c
        JOIN norm_proveedor p ON p.id_proveedor = c.id_proveedor
        JOIN norm_anden a ON a.id_anden = c.id_anden
        JOIN norm_cita_material cm ON cm.id_cita = c.id_cita
        JOIN norm_material m ON m.id_material = cm.id_material
        JOIN norm_categoria cat ON cat.id_categoria = m.id_categoria
        EXCEPT
        SELECT * FROM hoja_plana_citas
    ) diff2) AS tuplas_espurias;
