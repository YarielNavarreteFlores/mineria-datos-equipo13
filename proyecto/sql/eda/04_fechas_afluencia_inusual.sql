-- Fechas con afluencia inusual frente al mismo día de la semana
-- del mismo sistema, dentro de ocho semanas a cada lado.
WITH diarios AS (
    SELECT
        u.sistema,
        f.fecha_id AS fecha,
        COUNT(*) AS unidades_registradas,
        SUM(f.afluencia) AS afluencia_diaria
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u
      ON u.unidad_id = f.unidad_id
    WHERE f.fecha_id >= DATE '2022-01-01'
      AND f.fecha_id <  DATE '2026-08-01'
    GROUP BY u.sistema, f.fecha_id
    HAVING COUNT(f.afluencia) = COUNT(*)
),
referencias AS (
    SELECT
        d.sistema,
        d.fecha,
        d.unidades_registradas,
        d.afluencia_diaria,
        COUNT(r.fecha) AS dias_referencia,
        percentile_disc(0.25) WITHIN GROUP (
            ORDER BY r.afluencia_diaria
        ) AS q1,
        percentile_disc(0.75) WITHIN GROUP (
            ORDER BY r.afluencia_diaria
        ) AS q3
    FROM diarios AS d
    LEFT JOIN diarios AS r
      ON r.sistema = d.sistema
     AND r.fecha BETWEEN d.fecha - 56 AND d.fecha + 56
     AND r.fecha <> d.fecha
     AND EXTRACT(ISODOW FROM r.fecha) = EXTRACT(ISODOW FROM d.fecha)
    GROUP BY d.sistema, d.fecha, d.unidades_registradas, d.afluencia_diaria
),
limites AS (
    SELECT
        referencias.*,
        q1 - 1.5 * (q3 - q1) AS limite_inferior,
        q3 + 1.5 * (q3 - q1) AS limite_superior
    FROM referencias
)
SELECT
    sistema,
    fecha,
    unidades_registradas,
    afluencia_diaria,
    dias_referencia,
    limite_inferior,
    limite_superior,
    CASE
        WHEN dias_referencia < 8 THEN 'REFERENCIA_INSUFICIENTE'
        WHEN q1 = q3 THEN 'SIN_DISPERSION_CENTRAL'
        WHEN afluencia_diaria < limite_inferior THEN 'BAJA'
        WHEN afluencia_diaria > limite_superior THEN 'ALTA'
        ELSE 'DENTRO_DEL_RANGO'
    END AS resultado
FROM limites
ORDER BY sistema, fecha;