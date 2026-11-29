-- Compara la estrella reconstruida contra la base histórica, por sistema.
WITH estrella AS (
    SELECT
        f.fecha_id AS fecha,
        u.sistema,
        u.unidad_operativa,
        u.origen_unidad_operativa,
        c.estado_calidad,
        f.afluencia
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u ON u.unidad_id = f.unidad_id
    JOIN proyecto.dim_estado_calidad AS c ON c.calidad_id = f.calidad_id
),
comparacion AS (
    SELECT
        COALESCE(h.sistema, e.sistema) AS sistema,
        h.fecha IS NOT NULL AS en_historica,
        e.fecha IS NOT NULL AS en_estrella,
        h.afluencia IS DISTINCT FROM e.afluencia AS dif_afluencia,
        h.estado_calidad IS DISTINCT FROM e.estado_calidad AS dif_calidad,
        h.origen_unidad_operativa IS DISTINCT FROM e.origen_unidad_operativa
            AS dif_procedencia
    FROM proyecto.afluencia_diaria_historica AS h
    FULL JOIN estrella AS e USING (fecha, sistema, unidad_operativa)
)
SELECT
    sistema,
    COUNT(*) FILTER (WHERE en_historica) AS claves_historicas,
    COUNT(*) FILTER (WHERE en_estrella) AS hechos_estrella,
    COUNT(*) FILTER (WHERE NOT en_estrella) AS faltan_en_estrella,
    COUNT(*) FILTER (WHERE NOT en_historica) AS sobran_en_estrella,
    COUNT(*) FILTER (
        WHERE en_historica AND en_estrella AND dif_afluencia
    ) AS diferencias_afluencia,
    COUNT(*) FILTER (
        WHERE en_historica AND en_estrella AND dif_calidad
    ) AS diferencias_calidad,
    COUNT(*) FILTER (
        WHERE en_historica AND en_estrella AND dif_procedencia
    ) AS diferencias_procedencia
FROM comparacion
GROUP BY sistema
ORDER BY sistema;