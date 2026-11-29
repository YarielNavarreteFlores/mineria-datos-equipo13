-- Equipo 13 · Modelo dimensional de afluencia diaria
-- Base: mineria_datos_2026b
-- Fuente: proyecto.afluencia_diaria_historica

BEGIN;

-- 1. Calendario continuo entre los extremos de la histórica.
-- PostgreSQL calcula año, trimestre, mes y día de semana automáticamente.
WITH limites AS (
    SELECT MIN(fecha) AS inicio, MAX(fecha) AS fin
    FROM proyecto.afluencia_diaria_historica
)
INSERT INTO proyecto.dim_fecha (fecha_id)
SELECT limites.inicio + dias.desplazamiento
FROM limites
CROSS JOIN LATERAL
    generate_series(0, limites.fin - limites.inicio) AS dias(desplazamiento)
ON CONFLICT (fecha_id) DO NOTHING;

-- 2. Una unidad por sistema y nombre, con la procedencia de la fuente.
INSERT INTO proyecto.dim_unidad_operativa (
    sistema,
    unidad_operativa,
    tipo_unidad,
    origen_unidad_operativa
)
SELECT DISTINCT
    sistema,
    unidad_operativa,
    CASE
        WHEN sistema = 'RTP' THEN 'SERVICIO'
        WHEN sistema = 'Tren Ligero' THEN 'SISTEMA_COMPLETO'
        ELSE 'LINEA'
    END,
    origen_unidad_operativa
FROM proyecto.afluencia_diaria_historica
ON CONFLICT (sistema, unidad_operativa) DO NOTHING;

-- 3. Catálogo completo admitido por la histórica.
-- El script 01 reserva calidad_id = 1 para OK.
INSERT INTO proyecto.dim_estado_calidad (
    calidad_id,
    estado_calidad,
    descripcion
)
VALUES
    (1, 'OK',
        'Afluencia conocida. Puede ser cero.'),
    (2, 'COLISION',
        'La fuente presenta una colisión que impide determinar la afluencia.'),
    (3, 'COLISION_Y_NULL',
        'El grupo presenta colisión y valores faltantes.'),
    (4, 'AFLUENCIA_INCOMPLETA',
        'Falta al menos un componente necesario para calcular la afluencia.'),
    (5, 'ESTRUCTURA_INESPERADA',
        'La estructura observada impide obtener una afluencia válida.'),
    (6, 'SIN_DATO_PREVIO_AL_PRIMER_VALOR',
        'La fecha precede al primer valor conocido de la línea de Metrobús.')
ON CONFLICT (calidad_id) DO UPDATE
SET estado_calidad = EXCLUDED.estado_calidad,
    descripcion = EXCLUDED.descripcion;

COMMIT;

-- Control de la carga.
SELECT
    MIN(fecha_id) AS primera_fecha,
    MAX(fecha_id) AS ultima_fecha,
    COUNT(*) AS dias_calendario,
    (SELECT COUNT(*) FROM proyecto.dim_unidad_operativa) AS unidades_cargadas,
    (SELECT COUNT(DISTINCT (sistema, unidad_operativa))
     FROM proyecto.afluencia_diaria_historica) AS unidades_esperadas,
    (SELECT COUNT(*) FROM proyecto.dim_estado_calidad) AS estados_catalogo,
    (SELECT COUNT(*) FROM proyecto.hecho_afluencia_unidad_dia) AS hechos
FROM proyecto.dim_fecha;