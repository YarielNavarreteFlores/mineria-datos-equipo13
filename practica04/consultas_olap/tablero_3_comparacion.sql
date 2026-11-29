SELECT date_trunc('month',t.fecha)::date AS mes_ingreso,
       COUNT(*) FILTER (WHERE a.tipo_paciente=1) AS ambulatorios,
       COUNT(*) FILTER (WHERE a.tipo_paciente=2) AS hospitalizados
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
LEFT JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)
GROUP BY 1 ORDER BY 1;
