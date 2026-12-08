# Práctica 5 · Correlaciones y clasificación de hospitalización por COVID-19

El equipo comparó cuatro cubos de vigilancia epidemiológica para estudiar qué variables se asocian con la hospitalización y cómo cambia la clasificación al incorporar información clínica. La práctica parte del [modelo dimensional de P3](../practica03/) y del [lattice de P4](../practica04/).

## Resultados y evidencia

En las cinco evaluaciones guardadas, Random Forest sobre el cubo clínico obtuvo el mayor F1 de hospitalización (0.3181) y AUC-ROC (0.8802). Recuperó el 73.61 % de los hospitalizados. Su precisión de 20.29 % indica que aproximadamente una de cada cinco alertas correspondió a un hospitalizado. La matriz registra 15,078 positivos verdaderos y 59,244 falsas alertas.

- [Reporte PDF](reporte/Reporte_Practica_5_Equipo13.pdf) y [Word](reporte/Reporte_Practica_5_Equipo13.docx)
- [Métricas por cubo y algoritmo](resultados/metricas_modelos.csv), [matrices de confusión](resultados/matriz_confusion.csv) y [correlaciones](resultados/correlaciones_pares.csv)
- [Gráficas, arquitectura y capturas de Metabase](evidencias/)
- [Prompts de interpretación](interpretacion/). El ZIP de revisión incluía dos archivos llamados `respuesta_llm_*.txt` que solo contenían instrucciones de PowerShell para guardar el portapapeles. Se omitieron de la publicación. La interpretación disponible está en el reporte.

## Reproducción

1. Cargar el esquema de P3 en PostgreSQL y ejecutar [la vista de trabajo](sql/01_vista_p5_ml.sql).
2. Configurar PySpark 3.5, Java y el controlador JDBC PostgreSQL 42.7.4. Definir la contraseña en la variable de entorno `PGPASSWORD`. La prueba inicial usa PostgreSQL local, usuario `postgres` y base `covid20a23sedi`.
3. Desde [codigo/](codigo/), ejecutar con Python los scripts 00, 01 y 02 para probar JDBC, calcular correlaciones y comparar modelos. Las salidas tabulares se guardan en [resultados/](resultados/).
4. El script 03 envía los prompts a Qwen mediante Ollama y escribe las respuestas. El 04 genera las gráficas a partir de los CSV. Las [consultas de Metabase](sql/02_consultas_metabase.sql) permiten reconstruir las tarjetas.
