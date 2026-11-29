SELECT
    a.tipo_paciente,
    COUNT(*) AS registros,
    COUNT(p.edad) AS registros_con_edad,
    MIN(p.edad) AS edad_minima,
    MAX(p.edad) AS edad_maxima,
    ROUND(AVG(p.edad), 2) AS edad_promedio
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_perfil_demografico p USING (id_perfil)
LEFT JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)
GROUP BY 1
ORDER BY 1;
