-- =====================================================================
-- Citas de recibo de materiales: esquema relacional (PostgreSQL 16)
-- Proyecto propio, Bases de Datos, ESCOM-IPN.
-- Se ejecuta solo, una vez, cuando Docker crea la base por primera vez.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Catálogos
-- ---------------------------------------------------------------------
CREATE TABLE proveedor (
    id_proveedor  SERIAL       PRIMARY KEY,
    rfc           VARCHAR(13)  NOT NULL UNIQUE,
    nombre        VARCHAR(120) NOT NULL,
    correo        VARCHAR(120) NOT NULL,
    activo        BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_proveedor_rfc    CHECK (LENGTH(rfc) BETWEEN 12 AND 13),
    CONSTRAINT ck_proveedor_correo CHECK (correo LIKE '%_@_%._%')
);

CREATE TABLE transportista (
    id_transportista SERIAL       PRIMARY KEY,
    nombre           VARCHAR(120) NOT NULL,
    telefono         VARCHAR(15)  NOT NULL,
    CONSTRAINT ck_transportista_tel CHECK (telefono ~ '^[0-9]{10,15}$')
);

CREATE TABLE anden (
    id_anden  SERIAL      PRIMARY KEY,
    codigo    VARCHAR(10) NOT NULL UNIQUE,
    activo    BOOLEAN     NOT NULL DEFAULT TRUE
);

CREATE TABLE categoria_material (
    id_categoria SERIAL      PRIMARY KEY,
    nombre       VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE material (
    id_material   SERIAL       PRIMARY KEY,
    sku           VARCHAR(20)  NOT NULL UNIQUE,
    descripcion   VARCHAR(120) NOT NULL,
    unidad_medida VARCHAR(5)   NOT NULL,
    id_categoria  INTEGER      NOT NULL,
    CONSTRAINT ck_material_unidad CHECK (unidad_medida IN ('PZA', 'KG', 'LT', 'CAJA')),
    CONSTRAINT fk_material_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria_material (id_categoria)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- Jerarquía de especialización (EER): usuario -> programador | operador
-- Disjunta y total: todo usuario es exactamente uno de los dos.
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario SERIAL       PRIMARY KEY,
    nombre     VARCHAR(120) NOT NULL,
    correo     VARCHAR(120) NOT NULL UNIQUE,
    tipo       CHAR(1)      NOT NULL,
    CONSTRAINT ck_usuario_tipo   CHECK (tipo IN ('P', 'O')),
    CONSTRAINT ck_usuario_correo CHECK (correo LIKE '%_@_%._%'),
    CONSTRAINT uq_usuario_id_tipo UNIQUE (id_usuario, tipo)
);

CREATE TABLE programador_cita (
    id_usuario INTEGER PRIMARY KEY,
    tipo       CHAR(1) NOT NULL DEFAULT 'P',
    turno      VARCHAR(10) NOT NULL,
    CONSTRAINT ck_programador_tipo  CHECK (tipo = 'P'),
    CONSTRAINT ck_programador_turno CHECK (turno IN ('MATUTINO', 'VESPERTINO')),
    CONSTRAINT fk_programador_usuario FOREIGN KEY (id_usuario, tipo)
        REFERENCES usuario (id_usuario, tipo)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE operador_anden (
    id_usuario INTEGER PRIMARY KEY,
    tipo       CHAR(1) NOT NULL DEFAULT 'O',
    id_anden_base INTEGER,
    CONSTRAINT ck_operador_tipo CHECK (tipo = 'O'),
    CONSTRAINT fk_operador_usuario FOREIGN KEY (id_usuario, tipo)
        REFERENCES usuario (id_usuario, tipo)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_operador_anden FOREIGN KEY (id_anden_base)
        REFERENCES anden (id_anden)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---------------------------------------------------------------------
-- Cita: lo que se programa
-- ---------------------------------------------------------------------
CREATE TABLE cita (
    id_cita          SERIAL      PRIMARY KEY,
    id_proveedor     INTEGER     NOT NULL,
    id_transportista INTEGER     NOT NULL,
    id_anden         INTEGER     NOT NULL,
    id_programador   INTEGER     NOT NULL,
    fecha_programada DATE        NOT NULL,
    hora_inicio      TIME        NOT NULL,
    hora_fin         TIME        NOT NULL,
    estado           VARCHAR(12) NOT NULL DEFAULT 'PROGRAMADA',
    creada_en        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT ck_cita_estado  CHECK (estado IN ('PROGRAMADA', 'EN_ANDEN', 'COMPLETADA', 'CANCELADA')),
    CONSTRAINT ck_cita_horario CHECK (hora_fin > hora_inicio),
    -- Un andén no puede tener dos citas que empiezan a la misma hora el mismo día.
    CONSTRAINT uq_cita_anden_horario UNIQUE (id_anden, fecha_programada, hora_inicio),
    CONSTRAINT fk_cita_proveedor FOREIGN KEY (id_proveedor)
        REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cita_transportista FOREIGN KEY (id_transportista)
        REFERENCES transportista (id_transportista) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cita_anden FOREIGN KEY (id_anden)
        REFERENCES anden (id_anden) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cita_programador FOREIGN KEY (id_programador)
        REFERENCES programador_cita (id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Relación muchos a muchos: qué materiales y cuánto trae cada cita.
CREATE TABLE cita_material (
    id_cita             INTEGER       NOT NULL,
    id_material         INTEGER       NOT NULL,
    cantidad_programada NUMERIC(12,2) NOT NULL,
    CONSTRAINT pk_cita_material PRIMARY KEY (id_cita, id_material),
    CONSTRAINT ck_cita_material_cant CHECK (cantidad_programada > 0),
    CONSTRAINT fk_cm_cita FOREIGN KEY (id_cita)
        REFERENCES cita (id_cita) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_cm_material FOREIGN KEY (id_material)
        REFERENCES material (id_material) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- Recepción: lo que realmente pasó (relación 1:1 con la cita)
-- ---------------------------------------------------------------------
CREATE TABLE recepcion (
    id_cita          INTEGER     PRIMARY KEY,
    id_operador      INTEGER     NOT NULL,
    hora_llegada     TIMESTAMPTZ NOT NULL,
    inicio_descarga  TIMESTAMPTZ NOT NULL,
    fin_descarga     TIMESTAMPTZ NOT NULL,
    CONSTRAINT ck_recepcion_orden CHECK (
        hora_llegada <= inicio_descarga AND inicio_descarga < fin_descarga),
    CONSTRAINT fk_recepcion_cita FOREIGN KEY (id_cita)
        REFERENCES cita (id_cita) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_recepcion_operador FOREIGN KEY (id_operador)
        REFERENCES operador_anden (id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Cantidades recibidas y rechazadas por material. La llave foránea compuesta
-- garantiza que solo se reciba un material que sí estaba programado en la cita.
CREATE TABLE recepcion_material (
    id_cita            INTEGER       NOT NULL,
    id_material        INTEGER       NOT NULL,
    cantidad_recibida  NUMERIC(12,2) NOT NULL,
    cantidad_rechazada NUMERIC(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT pk_recepcion_material PRIMARY KEY (id_cita, id_material),
    CONSTRAINT ck_rm_cantidades CHECK (cantidad_recibida >= 0 AND cantidad_rechazada >= 0),
    CONSTRAINT fk_rm_recepcion FOREIGN KEY (id_cita)
        REFERENCES recepcion (id_cita) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rm_cita_material FOREIGN KEY (id_cita, id_material)
        REFERENCES cita_material (id_cita, id_material) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Índices para las consultas más comunes (llaves foráneas y fecha).
CREATE INDEX ix_cita_fecha      ON cita (fecha_programada);
CREATE INDEX ix_cita_proveedor  ON cita (id_proveedor);
CREATE INDEX ix_material_categ  ON material (id_categoria);
