-- =====================================================================
-- Práctica 3 - Ejercicio 6.2: Script DDL del Proyecto Propio
-- Sistema de Citas de Recibo de Materiales (recibo_citas)
-- Motor: PostgreSQL 16
-- Autor: Angel Ignacio Saavedra Lopez (@AngelSL1405) - Grupo 3CV4
-- =====================================================================

CREATE TABLE proveedor (
    id_proveedor SERIAL,
    rfc VARCHAR(13) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    correo VARCHAR(120) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_proveedor PRIMARY KEY (id_proveedor),
    CONSTRAINT uq_proveedor_rfc UNIQUE (rfc),
    CONSTRAINT ck_proveedor_rfc_len CHECK (char_length(rfc) IN (12, 13)),
    CONSTRAINT ck_proveedor_correo CHECK (correo ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

CREATE TABLE transportista (
    id_transportista SERIAL,
    nombre VARCHAR(120) NOT NULL,
    telefono VARCHAR(15) NOT NULL,
    CONSTRAINT pk_transportista PRIMARY KEY (id_transportista),
    CONSTRAINT ck_transportista_tel CHECK (telefono ~ '^[0-9]{10,15}$')
);

CREATE TABLE anden (
    id_anden SERIAL,
    codigo VARCHAR(10) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_anden PRIMARY KEY (id_anden),
    CONSTRAINT uq_anden_codigo UNIQUE (codigo)
);

CREATE TABLE categoria_material (
    id_categoria SERIAL,
    nombre VARCHAR(80) NOT NULL,
    CONSTRAINT pk_categoria_material PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre)
);

CREATE TABLE material (
    id_material SERIAL,
    sku VARCHAR(30) NOT NULL,
    descripcion VARCHAR(160) NOT NULL,
    unidad_medida VARCHAR(10) NOT NULL,
    id_categoria INTEGER NOT NULL,
    CONSTRAINT pk_material PRIMARY KEY (id_material),
    CONSTRAINT uq_material_sku UNIQUE (sku),
    CONSTRAINT ck_material_unidad CHECK (unidad_medida IN ('PZA', 'KG', 'LT', 'CAJA')),
    CONSTRAINT fk_material_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria_material (id_categoria)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE usuario (
    id_usuario SERIAL,
    nombre VARCHAR(120) NOT NULL,
    correo VARCHAR(120) NOT NULL,
    tipo CHAR(1) NOT NULL,
    CONSTRAINT pk_usuario PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuario_correo UNIQUE (correo),
    CONSTRAINT uq_usuario_id_tipo UNIQUE (id_usuario, tipo),
    CONSTRAINT ck_usuario_tipo CHECK (tipo IN ('P', 'O')),
    CONSTRAINT ck_usuario_correo CHECK (correo ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

CREATE TABLE programador_cita (
    id_usuario INTEGER NOT NULL,
    tipo CHAR(1) NOT NULL DEFAULT 'P',
    turno VARCHAR(15) NOT NULL,
    ext_tel VARCHAR(10),
    CONSTRAINT pk_programador_cita PRIMARY KEY (id_usuario),
    CONSTRAINT ck_programador_tipo CHECK (tipo = 'P'),
    CONSTRAINT ck_programador_turno CHECK (turno IN ('MATUTINO', 'VESPERTINO')),
    CONSTRAINT fk_programador_usuario FOREIGN KEY (id_usuario, tipo)
        REFERENCES usuario (id_usuario, tipo)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE operador_anden (
    id_usuario INTEGER NOT NULL,
    tipo CHAR(1) NOT NULL DEFAULT 'O',
    id_anden_base INTEGER,
    cert_montacargas BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_operador_anden PRIMARY KEY (id_usuario),
    CONSTRAINT ck_operador_tipo CHECK (tipo = 'O'),
    CONSTRAINT fk_operador_usuario FOREIGN KEY (id_usuario, tipo)
        REFERENCES usuario (id_usuario, tipo)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_operador_anden FOREIGN KEY (id_anden_base)
        REFERENCES anden (id_anden)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE cita (
    id_cita SERIAL,
    id_proveedor INTEGER NOT NULL,
    id_transportista INTEGER NOT NULL,
    id_anden INTEGER NOT NULL,
    id_programador INTEGER NOT NULL,
    fecha_programada DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'PROGRAMADA',
    creada_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT pk_cita PRIMARY KEY (id_cita),
    CONSTRAINT uq_cita_anden_horario UNIQUE (id_anden, fecha_programada, hora_inicio),
    CONSTRAINT ck_cita_horario CHECK (hora_fin > hora_inicio),
    CONSTRAINT ck_cita_estado CHECK (estado IN ('PROGRAMADA', 'EN_ANDEN', 'COMPLETADA', 'CANCELADA')),
    CONSTRAINT fk_cita_proveedor FOREIGN KEY (id_proveedor)
        REFERENCES proveedor (id_proveedor) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cita_transportista FOREIGN KEY (id_transportista)
        REFERENCES transportista (id_transportista) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cita_anden FOREIGN KEY (id_anden)
        REFERENCES anden (id_anden) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cita_programador FOREIGN KEY (id_programador)
        REFERENCES programador_cita (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE cita_material (
    id_cita INTEGER NOT NULL,
    id_material INTEGER NOT NULL,
    cantidad_programada NUMERIC(12,2) NOT NULL,
    CONSTRAINT pk_cita_material PRIMARY KEY (id_cita, id_material),
    CONSTRAINT ck_cita_material_cant CHECK (cantidad_programada > 0),
    CONSTRAINT fk_cita_material_cita FOREIGN KEY (id_cita)
        REFERENCES cita (id_cita) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cita_material_material FOREIGN KEY (id_material)
        REFERENCES material (id_material) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE recepcion (
    id_cita INTEGER NOT NULL,
    id_operador INTEGER NOT NULL,
    hora_llegada TIMESTAMPTZ NOT NULL,
    inicio_descarga TIMESTAMPTZ NOT NULL,
    fin_descarga TIMESTAMPTZ NOT NULL,
    CONSTRAINT pk_recepcion PRIMARY KEY (id_cita),
    CONSTRAINT ck_recepcion_tiempos CHECK (hora_llegada <= inicio_descarga AND inicio_descarga < fin_descarga),
    CONSTRAINT fk_recepcion_cita FOREIGN KEY (id_cita)
        REFERENCES cita (id_cita) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_recepcion_operador FOREIGN KEY (id_operador)
        REFERENCES operador_anden (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE recepcion_material (
    id_cita INTEGER NOT NULL,
    id_material INTEGER NOT NULL,
    cantidad_recibida NUMERIC(12,2) NOT NULL,
    cantidad_rechazada NUMERIC(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT pk_recepcion_material PRIMARY KEY (id_cita, id_material),
    CONSTRAINT ck_rec_mat_recibida CHECK (cantidad_recibida >= 0),
    CONSTRAINT ck_rec_mat_rechazada CHECK (cantidad_rechazada >= 0),
    CONSTRAINT fk_rec_mat_recepcion FOREIGN KEY (id_cita)
        REFERENCES recepcion (id_cita) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_rec_mat_cita_material FOREIGN KEY (id_cita, id_material)
        REFERENCES cita_material (id_cita, id_material) ON DELETE CASCADE ON UPDATE CASCADE
);
