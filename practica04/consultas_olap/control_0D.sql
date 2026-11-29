SELECT current_database() AS base_conectada,
       COUNT(*) AS registros_vigilancia,
       COUNT(DISTINCT f.id_registro) AS identificadores_distintos,
       COUNT(p.edad) AS registros_con_edad,
       MIN(p.edad) AS edad_minima, MAX(p.edad) AS edad_maxima,
       ROUND(AVG(p.edad), 2) AS edad_promedio
FROM p3_covid.fact_registro_covid AS f
LEFT JOIN p3_covid.dim_perfil_demografico AS p ON p.id_perfil = f.id_perfil;
