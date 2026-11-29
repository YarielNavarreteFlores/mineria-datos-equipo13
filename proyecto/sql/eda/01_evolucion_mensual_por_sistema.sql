-- Evolución mensual de la afluencia diaria en la ventana común.
WITH calendario AS (
    SELECT fecha_id, date_trunc('month', fecha_id)::date AS mes
    FROM proyecto.dim_fecha
    WHERE fecha_id BETWEEN DATE '2022-01-01' AND DATE '2026-07-31'
),
sistemas AS (
    SELECT DISTINCT sistema
    FROM proyecto.dim_unidad_operativa
),
por_dia AS (
    SELECT
        u.sistema,
        f.fecha_id,
        COUNT(*) AS unidades_registradas,
        COUNT(f.afluencia) AS unidades_con_dato,
        SUM(f.afluencia) AS suma_conocida
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u ON u.unidad_id = f.unidad_id
    JOIN calendario AS c ON c.fecha_id = f.fecha_id
    GROUP BY u.sistema, f.fecha_id
),
por_mes AS (
    SELECT
        s.sistema,
        c.mes,
        COUNT(*) AS dias_calendario,
        COUNT(*) FILTER (
            WHERE d.unidades_con_dato = d.unidades_registradas
        ) AS dias_incluidos,
        COUNT(*) FILTER (
            WHERE d.unidades_con_dato < d.unidades_registradas
        ) AS dias_con_afluencia_faltante,
        COUNT(*) FILTER (WHERE d.fecha_id IS NULL) AS dias_sin_registros,
        ROUND(AVG(d.suma_conocida) FILTER (
            WHERE d.unidades_con_dato = d.unidades_registradas
        ), 2) AS afluencia_diaria_promedio
    FROM sistemas AS s
    CROSS JOIN calendario AS c
    LEFT JOIN por_dia AS d
        ON d.sistema = s.sistema AND d.fecha_id = c.fecha_id
    GROUP BY s.sistema, c.mes
)
SELECT
    por_mes.*,
    ROUND(100.0 * dias_incluidos / dias_calendario, 2) AS pct_dias_incluidos
FROM por_mes
ORDER BY mes, sistema;