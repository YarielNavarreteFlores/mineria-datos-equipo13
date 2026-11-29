-- Afluencia diaria promedio de lunes a viernes y de sábado a domingo.
-- Grano del resultado: una fila por sistema y mes.
WITH calendario AS (
    SELECT
        fecha_id,
        date_trunc('month', fecha_id)::date AS mes,
        fin_de_semana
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
        h.fecha_id,
        -- Si falta afluencia en alguna unidad registrada,
        -- la suma diaria queda NULL y se excluye del promedio.
        CASE WHEN COUNT(h.afluencia) = COUNT(*)
             THEN SUM(h.afluencia)
        END AS afluencia_dia
    FROM proyecto.hecho_afluencia_unidad_dia AS h
    JOIN proyecto.dim_unidad_operativa AS u ON u.unidad_id = h.unidad_id
    JOIN calendario AS c ON c.fecha_id = h.fecha_id
    GROUP BY u.sistema, h.fecha_id
),
por_mes AS (
    SELECT
        s.sistema,
        c.mes,
        COUNT(*) FILTER (WHERE NOT c.fin_de_semana) AS dias_lv_calendario,
        COUNT(d.afluencia_dia) FILTER (WHERE NOT c.fin_de_semana) AS dias_lv_incluidos,
        COUNT(*) FILTER (WHERE c.fin_de_semana) AS dias_sd_calendario,
        COUNT(d.afluencia_dia) FILTER (WHERE c.fin_de_semana) AS dias_sd_incluidos,
        AVG(d.afluencia_dia) FILTER (WHERE NOT c.fin_de_semana) AS promedio_lv,
        AVG(d.afluencia_dia) FILTER (WHERE c.fin_de_semana) AS promedio_sd
    FROM sistemas AS s
    CROSS JOIN calendario AS c
    LEFT JOIN por_dia AS d
        ON d.sistema = s.sistema AND d.fecha_id = c.fecha_id
    GROUP BY s.sistema, c.mes
)
SELECT
    sistema,
    mes,
    dias_lv_calendario,
    dias_lv_incluidos,
    dias_sd_calendario,
    dias_sd_incluidos,
    ROUND(promedio_lv, 2) AS promedio_lunes_viernes,
    ROUND(promedio_sd, 2) AS promedio_sabado_domingo,
    ROUND(100 * (promedio_sd - promedio_lv) / NULLIF(promedio_lv, 0), 2)
        AS variacion_fin_semana_pct
FROM por_mes
ORDER BY mes, sistema;