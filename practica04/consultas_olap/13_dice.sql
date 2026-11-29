SELECT date_trunc('month', t.fecha)::date AS mes_ingreso,
       r.nombre_municipio AS alcaldia_residencia, a.tipo_paciente, COUNT(*) AS registros
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
LEFT JOIN p3_covid.dim_residencia r USING (id_residencia)
LEFT JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)
WHERE r.entidad_res = 9 AND r.nombre_municipio IN ('ÁLVARO OBREGÓN','IZTAPALAPA')
  AND t.fecha >= DATE '2022-01-01' AND t.fecha < DATE '2022-03-01'
  AND a.tipo_paciente IN (1, 2)
GROUP BY 1, 2, 3 ORDER BY 1, 2, 3;
