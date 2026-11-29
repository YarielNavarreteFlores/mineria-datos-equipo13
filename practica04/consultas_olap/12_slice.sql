SELECT
    a.tipo_paciente,
    r.entidad_res,
    r.municipio_res,
    r.nombre_entidad,
    r.nombre_municipio,
    date_trunc('month', t.fecha)::date AS mes_ingreso,
    COUNT(*) AS registros,
    COUNT(p.edad) AS registros_con_edad,
    MIN(p.edad) AS edad_minima,
    MAX(p.edad) AS edad_maxima,
    ROUND(AVG(p.edad), 2) AS edad_promedio
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_perfil_demografico p USING (id_perfil)
LEFT JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)
LEFT JOIN p3_covid.dim_residencia r USING (id_residencia)
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
WHERE a.tipo_paciente = 2
GROUP BY 1, 2, 3, 4, 5, 6
ORDER BY 1, 2, 3, 4, 5, 6;
