-- Pregunta OLAP 1: afluencia diaria promedio por sistema y tipo de día.
-- Ventana común validada: 2022-01-01 a 2026-07-31, inclusive.

WITH calendario AS (
    SELECT fecha_id, fin_de_semana
    FROM proyecto.dim_fecha
    WHERE fecha_id BETWEEN DATE '2022-01-01' AND DATE '2026-07-31'
),
sistemas AS (
    SELECT DISTINCT sistema
    FROM proyecto.dim_unidad_operativa
),
afluencia_diaria AS (
    SELECT
        u.sistema,
        f.fecha_id,
        COUNT(*) AS unidades_registradas,
        COUNT(f.afluencia) AS unidades_con_dato,
        SUM(f.afluencia) AS afluencia_conocida
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u ON u.unidad_id = f.unidad_id
    JOIN calendario AS c ON c.fecha_id = f.fecha_id
    GROUP BY u.sistema, f.fecha_id
)
SELECT
    s.sistema,
    CASE WHEN c.fin_de_semana THEN 'Sábado y domingo'
         ELSE 'Lunes a viernes'
    END AS tipo_dia,
    COUNT(*) AS dias_calendario,
    COUNT(*) FILTER (
        WHERE a.unidades_con_dato = a.unidades_registradas
    ) AS dias_incluidos,
    COUNT(*) FILTER (
        WHERE a.unidades_con_dato < a.unidades_registradas
    ) AS dias_con_afluencia_faltante,
    COUNT(*) FILTER (
        WHERE a.fecha_id IS NULL
    ) AS dias_sin_registros,
    ROUND(
        AVG(a.afluencia_conocida) FILTER (
            WHERE a.unidades_con_dato = a.unidades_registradas
        ), 2
    ) AS afluencia_diaria_promedio
FROM sistemas AS s
CROSS JOIN calendario AS c
LEFT JOIN afluencia_diaria AS a
    ON a.sistema = s.sistema AND a.fecha_id = c.fecha_id
GROUP BY s.sistema, c.fin_de_semana
ORDER BY s.sistema, c.fin_de_semana;