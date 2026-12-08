CREATE SCHEMA IF NOT EXISTS p5_ml;

CREATE OR REPLACE VIEW p5_ml.vw_dataset_ml AS
SELECT
    f.id_registro,
    t.anio,
    t.trimestre,
    t.mes,
    date_trunc('month', t.fecha)::date AS mes_ingreso,
    r.entidad_res,
    r.municipio_res,
    r.nombre_entidad,
    r.nombre_municipio,
    p.edad,
    CASE WHEN p.sexo = 1 THEN 'MUJER'
         WHEN p.sexo = 2 THEN 'HOMBRE'
         ELSE 'NO_ESPECIFICADO' END AS sexo_cat,
    CASE WHEN p.sexo = 2 THEN 1 WHEN p.sexo = 1 THEN 0 ELSE NULL END AS sexo_hombre,
    CASE WHEN a.tipo_paciente = 2 THEN 1 WHEN a.tipo_paciente = 1 THEN 0 ELSE NULL END AS hospitalizado,
    CASE WHEN f.id_fecha_def IS NOT NULL THEN 1 ELSE 0 END AS defuncion,
    CASE WHEN a.neumonia = 1 THEN 1 WHEN a.neumonia = 2 THEN 0 ELSE NULL END AS neumonia,
    CASE WHEN c.diabetes = 1 THEN 1 WHEN c.diabetes = 2 THEN 0 ELSE NULL END AS diabetes,
    CASE WHEN c.obesidad = 1 THEN 1 WHEN c.obesidad = 2 THEN 0 ELSE NULL END AS obesidad,
    CASE WHEN c.hipertension = 1 THEN 1 WHEN c.hipertension = 2 THEN 0 ELSE NULL END AS hipertension,
    CASE WHEN c.epoc = 1 THEN 1 WHEN c.epoc = 2 THEN 0 ELSE NULL END AS epoc,
    CASE WHEN c.asma = 1 THEN 1 WHEN c.asma = 2 THEN 0 ELSE NULL END AS asma,
    CASE WHEN c.inmusupr = 1 THEN 1 WHEN c.inmusupr = 2 THEN 0 ELSE NULL END AS inmusupr,
    CASE WHEN c.cardiovascular = 1 THEN 1 WHEN c.cardiovascular = 2 THEN 0 ELSE NULL END AS cardiovascular,
    CASE WHEN c.renal_cronica = 1 THEN 1 WHEN c.renal_cronica = 2 THEN 0 ELSE NULL END AS renal_cronica,
    CASE WHEN c.tabaquismo = 1 THEN 1 WHEN c.tabaquismo = 2 THEN 0 ELSE NULL END AS tabaquismo,
    d.clasificacion_final
FROM p3_covid.fact_registro_covid f
JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso
JOIN p3_covid.dim_residencia r USING (id_residencia)
JOIN p3_covid.dim_perfil_demografico p USING (id_perfil)
JOIN p3_covid.dim_comorbilidad c USING (id_comorbilidad)
JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)
JOIN p3_covid.dim_diagnostico d USING (id_diagnostico)
WHERE a.tipo_paciente IN (1, 2);

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE hospitalizado = 1) AS hospitalizados,
    ROUND(100.0 * COUNT(*) FILTER (WHERE hospitalizado = 1) / COUNT(*), 2) AS pct_hosp,
    COUNT(*) FILTER (WHERE defuncion = 1) AS defunciones,
    ROUND(100.0 * COUNT(*) FILTER (WHERE defuncion = 1) / COUNT(*), 2) AS pct_def,
    COUNT(*) FILTER (WHERE entidad_res = 9) AS registros_cdmx,
    COUNT(*) FILTER (WHERE clasificacion_final IN (1, 2, 3)) AS confirmados_covid
FROM p5_ml.vw_dataset_ml;