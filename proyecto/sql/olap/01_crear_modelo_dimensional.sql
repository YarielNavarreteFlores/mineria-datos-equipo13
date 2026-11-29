-- Proyecto de Minería de Datos · Equipo 13
-- Base de datos: mineria_datos_2026b
-- Etapa 01: crear las tres dimensiones y la tabla de hechos.

BEGIN;

CREATE TABLE proyecto.dim_fecha (
    fecha_id       date PRIMARY KEY,
    anio           integer GENERATED ALWAYS AS
                       (EXTRACT(YEAR FROM fecha_id)::integer) STORED,
    trimestre      integer GENERATED ALWAYS AS
                       (EXTRACT(QUARTER FROM fecha_id)::integer) STORED,
    mes            integer GENERATED ALWAYS AS
                       (EXTRACT(MONTH FROM fecha_id)::integer) STORED,
    dia_semana_iso integer GENERATED ALWAYS AS
                       (EXTRACT(ISODOW FROM fecha_id)::integer) STORED,
    fin_de_semana  boolean GENERATED ALWAYS AS
                       (EXTRACT(ISODOW FROM fecha_id) IN (6, 7)) STORED
);

CREATE TABLE proyecto.dim_unidad_operativa (
    unidad_id               integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sistema                 text NOT NULL,
    unidad_operativa        text NOT NULL,
    tipo_unidad             text NOT NULL,
    origen_unidad_operativa text NOT NULL,

    UNIQUE (sistema, unidad_operativa),
    CHECK (btrim(unidad_operativa) <> ''),

    CONSTRAINT ck_dim_unidad_regla_sistema CHECK (
        (sistema IN ('Metro', 'Metrobús', 'Cablebús', 'Trolebús')
            AND tipo_unidad = 'LINEA'
            AND origen_unidad_operativa = 'FUENTE')
        OR
        (sistema = 'RTP'
            AND tipo_unidad = 'SERVICIO'
            AND origen_unidad_operativa = 'FUENTE')
        OR
        (sistema = 'Tren Ligero'
            AND unidad_operativa = 'Sistema completo'
            AND tipo_unidad = 'SISTEMA_COMPLETO'
            AND origen_unidad_operativa = 'DERIVADA_CONSTANTE')
    )
);

CREATE TABLE proyecto.dim_estado_calidad (
    -- El identificador 1 se reserva para OK.
    calidad_id     smallint PRIMARY KEY,
    estado_calidad text NOT NULL UNIQUE,
    descripcion    text NOT NULL,

    CHECK (btrim(descripcion) <> ''),
    CHECK ((calidad_id = 1) = (estado_calidad = 'OK')),
    CHECK (estado_calidad IN (
        'OK',
        'COLISION',
        'COLISION_Y_NULL',
        'AFLUENCIA_INCOMPLETA',
        'ESTRUCTURA_INESPERADA',
        'SIN_DATO_PREVIO_AL_PRIMER_VALOR'
    ))
);

CREATE TABLE proyecto.hecho_afluencia_unidad_dia (
    fecha_id   date NOT NULL REFERENCES proyecto.dim_fecha (fecha_id),
    unidad_id  integer NOT NULL REFERENCES proyecto.dim_unidad_operativa (unidad_id),
    calidad_id smallint NOT NULL REFERENCES proyecto.dim_estado_calidad (calidad_id),
    afluencia  numeric(20,13),

    PRIMARY KEY (fecha_id, unidad_id),

    CONSTRAINT ck_hecho_calidad_afluencia CHECK (
        (calidad_id = 1) = (afluencia IS NOT NULL)
    )
);

COMMIT;