-- Pregunta OLAP 2: variación diaria por unidad en julio de 2026.
WITH por_unidad AS (
    SELECT
        u.sistema,
        u.unidad_operativa,
        COUNT(*) AS dias_registrados,
        COUNT(f.afluencia) AS dias_con_dato,
        AVG(f.afluencia) AS promedio_diario,
        STDDEV_SAMP(f.afluencia) AS desviacion_diaria
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u ON u.unidad_id = f.unidad_id
    WHERE u.sistema IN ('Metro', 'RTP')
      AND f.fecha_id >= DATE '2026-07-01'
      AND f.fecha_id <  DATE '2026-08-01'
    GROUP BY u.sistema, u.unidad_operativa
)
SELECT
    sistema,
    unidad_operativa,
    dias_registrados,
    dias_con_dato,
    dias_registrados - dias_con_dato AS dias_con_null,
    31 - dias_registrados AS dias_sin_registro,
    ROUND(promedio_diario, 2) AS afluencia_promedio,
    ROUND(desviacion_diaria, 2) AS desviacion_estandar,
    CASE WHEN dias_con_dato >= 2 THEN
        DENSE_RANK() OVER (
            PARTITION BY sistema
            ORDER BY desviacion_diaria DESC NULLS LAST
        )
    END AS posicion_variacion
FROM por_unidad
ORDER BY sistema, posicion_variacion NULLS LAST, unidad_operativa;