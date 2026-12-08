-- Tarjeta 1: KPIs generales del proyecto
SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE hospitalizado = 1) AS total_hospitalizados,
    ROUND(100.0 * COUNT(*) FILTER (WHERE hospitalizado = 1) / COUNT(*), 2) AS tasa_hosp_pct,
    COUNT(*) FILTER (WHERE defuncion = 1) AS total_defunciones,
    ROUND(100.0 * COUNT(*) FILTER (WHERE defuncion = 1) / COUNT(*), 2) AS tasa_letalidad_pct
FROM p5_ml.vw_dataset_ml;

-- Tarjeta 2: Top correlaciones de Pearson (Spark)
SELECT
    variable_a || ' vs ' || variable_b AS par,
    pearson_r,
    intensidad
FROM p5_ml.correlaciones_pares
ORDER BY abs_r DESC;

-- Tarjeta 3: Comparativa de modelos por cubo
SELECT
    cubo || ' (' || algoritmo || ')' AS modelo,
    accuracy,
    precision_hosp,
    recall_hosp,
    f1_hosp,
    f1_weighted,
    auc_roc,
    tiempo_segundos
FROM p5_ml.metricas_modelos
ORDER BY auc_roc DESC;

-- Tarjeta 4: Matriz de confusion por modelo
SELECT
    cubo,
    algoritmo,
    tn_amb_ok AS ambulatorios_correctos,
    fp_falsa_alerta AS falsas_alarmas,
    fn_hosp_perdido AS hospitalizados_no_detectados,
    tp_hosp_ok AS hospitalizados_detectados
FROM p5_ml.matriz_confusion
ORDER BY tp_hosp_ok DESC;

-- Tarjeta 5: Hospitalizados reales vs predichos por entidad (Top 15)
SELECT
    nombre_entidad,
    casos_test,
    hospitalizados_reales,
    hospitalizados_predichos,
    accuracy_pct
FROM p5_ml.predicciones_por_entidad
ORDER BY hospitalizados_reales DESC
LIMIT 15;