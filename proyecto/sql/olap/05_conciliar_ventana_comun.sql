WITH referencia AS (
    SELECT fecha, sistema, unidad_operativa, afluencia,
           estado_calidad, origen_unidad_operativa
    FROM proyecto.afluencia_diaria_multisistema
),
estrella_ventana AS (
    SELECT f.fecha_id AS fecha, u.sistema, u.unidad_operativa, f.afluencia,
           c.estado_calidad, u.origen_unidad_operativa
    FROM proyecto.hecho_afluencia_unidad_dia AS f
    JOIN proyecto.dim_unidad_operativa AS u ON u.unidad_id = f.unidad_id
    JOIN proyecto.dim_estado_calidad AS c ON c.calidad_id = f.calidad_id
    WHERE f.fecha_id BETWEEN DATE '2022-01-01' AND DATE '2026-07-31'
),
solo_referencia AS (
    SELECT * FROM referencia
    EXCEPT ALL
    SELECT * FROM estrella_ventana
),
solo_estrella AS (
    SELECT * FROM estrella_ventana
    EXCEPT ALL
    SELECT * FROM referencia
)
SELECT
    (SELECT COUNT(*) FROM referencia)       AS filas_referencia,
    (SELECT COUNT(*) FROM estrella_ventana) AS filas_estrella,
    (SELECT COUNT(*) FROM solo_referencia)  AS solo_en_referencia,
    (SELECT COUNT(*) FROM solo_estrella)    AS solo_en_estrella;