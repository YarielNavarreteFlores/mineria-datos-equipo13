SELECT date_trunc('month',t.fecha)::date AS mes_ingreso, COUNT(*) AS registros
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
GROUP BY 1 ORDER BY 1;
