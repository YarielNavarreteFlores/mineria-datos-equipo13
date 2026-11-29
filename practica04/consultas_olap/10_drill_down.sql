SELECT t.fecha AS fecha_ingreso, COUNT(*) AS registros_del_dia,
       SUM(COUNT(*)) OVER () AS total_enero
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
WHERE t.fecha >= DATE '2022-01-01' AND t.fecha < DATE '2022-02-01'
GROUP BY t.fecha ORDER BY t.fecha;
