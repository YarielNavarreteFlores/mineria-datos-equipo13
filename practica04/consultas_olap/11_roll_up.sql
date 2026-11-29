WITH por_municipio AS (
    SELECT r.nombre_entidad, r.entidad_res, r.municipio_res, COUNT(*) AS registros
    FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
    LEFT JOIN p3_covid.dim_residencia r USING (id_residencia)
    WHERE r.entidad_res = 9 AND t.fecha >= DATE '2022-01-01' AND t.fecha < DATE '2022-02-01'
    GROUP BY r.nombre_entidad, r.entidad_res, r.municipio_res
)
SELECT nombre_entidad, COUNT(*) AS grupos_de_residencia, SUM(registros) AS registros_entidad
FROM por_municipio GROUP BY nombre_entidad;
