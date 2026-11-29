-- Equipo 13 · Carga inicial de hechos para el corte histórico validado.
-- Base de datos: mineria_datos_2026b

DO $carga$
DECLARE
    total_hechos   bigint;
    con_afluencia  bigint;
    sin_afluencia  bigint;
BEGIN
    -- Evita que dos sesiones intenten la carga inicial al mismo tiempo.
    LOCK TABLE proyecto.hecho_afluencia_unidad_dia
        IN SHARE ROW EXCLUSIVE MODE;

    IF EXISTS (SELECT 1 FROM proyecto.hecho_afluencia_unidad_dia) THEN
        RAISE EXCEPTION
            'Carga inicial detenida: la tabla de hechos ya contiene filas.';
    END IF;

    INSERT INTO proyecto.hecho_afluencia_unidad_dia (
        fecha_id,
        unidad_id,
        calidad_id,
        afluencia
    )
    SELECT
        h.fecha,
        u.unidad_id,
        c.calidad_id,
        h.afluencia
    FROM proyecto.afluencia_diaria_historica AS h
    LEFT JOIN proyecto.dim_unidad_operativa AS u
        ON  u.sistema = h.sistema
        AND u.unidad_operativa = h.unidad_operativa
        AND u.origen_unidad_operativa = h.origen_unidad_operativa
    LEFT JOIN proyecto.dim_estado_calidad AS c
        ON c.estado_calidad = h.estado_calidad;

    SELECT
        COUNT(*),
        COUNT(afluencia),
        COUNT(*) FILTER (WHERE afluencia IS NULL)
    INTO total_hechos, con_afluencia, sin_afluencia
    FROM proyecto.hecho_afluencia_unidad_dia;

    IF total_hechos <> 168053
       OR con_afluencia <> 150572
       OR sin_afluencia <> 17481 THEN
        RAISE EXCEPTION
            'Carga revertida. Hechos: %, con afluencia: %, sin afluencia: %.',
            total_hechos, con_afluencia, sin_afluencia;
    END IF;
END;
$carga$;

-- Control visible en DBeaver.
SELECT
    COUNT(*) AS hechos_cargados,
    COUNT(afluencia) AS con_afluencia,
    COUNT(*) FILTER (WHERE afluencia IS NULL) AS sin_afluencia,
    COUNT(*) FILTER (
        WHERE fecha_id BETWEEN DATE '2022-01-01' AND DATE '2026-07-31'
    ) AS hechos_ventana_comun
FROM proyecto.hecho_afluencia_unidad_dia;