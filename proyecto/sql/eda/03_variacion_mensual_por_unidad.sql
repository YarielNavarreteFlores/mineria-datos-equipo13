-- Variación diaria por unidad y mes en la ventana común.
-- Se muestran las unidades con registros. El ranking exige cobertura mensual completa.
WITH por_unidad_mes AS (
    SELECT
        date_trunc('month', f.fecha_id)::date AS mes,
        u.sistema,
        u.unidad_operativa,
        COUNT(*) AS dias_registrados,
        COUNT(f.afluencia) AS dias_con_dato,
        AVG(f.afluencia) AS promedio_diario,
        STDDEV_SAMP(f.afluencia) AS desviacion_diaria
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u
      ON u.unidad_id = f.unidad_id
    WHERE u.sistema IN ('Metro', 'RTP')
      AND f.fecha_id >= DATE '2022-01-01'
      AND f.fecha_id <  DATE '2026-08-01'
    GROUP BY 1, 2, 3
),
cobertura AS (
    SELECT
        p.*,
        (mes + INTERVAL '1 month')::date - mes AS dias_calendario
    FROM por_unidad_mes AS p
)
SELECT
    mes,
    sistema,
    unidad_operativa,
    dias_calendario,
    dias_con_dato,
    dias_registrados - dias_con_dato AS dias_con_null,
    dias_calendario - dias_registrados AS dias_sin_registro,
    ROUND(promedio_diario, 2) AS afluencia_promedio,
    ROUND(desviacion_diaria, 2) AS desviacion_estandar,
    CASE WHEN dias_con_dato = dias_calendario THEN
        DENSE_RANK() OVER (
            PARTITION BY mes, sistema, (dias_con_dato = dias_calendario)
            ORDER BY desviacion_diaria DESC NULLS LAST
        )
    END AS posicion_variacion
FROM cobertura
ORDER BY mes, sistema, posicion_variacion NULLS LAST, unidad_operativa;