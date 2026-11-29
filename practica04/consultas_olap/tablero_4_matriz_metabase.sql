-- Editor SQL de Metabase. Configurar ambos parámetros como filtros de campo.
-- fecha_ingreso -> dim_fecha.fecha, alias t.fecha
-- alcaldia -> dim_residencia.nombre_municipio, alias r.nombre_municipio
SELECT date_trunc('month',t.fecha)::date AS mes_ingreso,
       r.nombre_municipio AS alcaldia_residencia,
       COUNT(*) FILTER (WHERE a.tipo_paciente=1) AS ambulatorios,
       COUNT(*) FILTER (WHERE a.tipo_paciente=2) AS hospitalizados,
       COUNT(*) AS total_registros
FROM p3_covid.fact_registro_covid f
LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
LEFT JOIN p3_covid.dim_residencia r USING (id_residencia)
LEFT JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)
WHERE r.entidad_res=9
[[AND {{fecha_ingreso}}]]
[[AND {{alcaldia}}]]
GROUP BY 1,r.municipio_res,r.nombre_municipio
ORDER BY mes_ingreso,total_registros DESC,alcaldia_residencia;
