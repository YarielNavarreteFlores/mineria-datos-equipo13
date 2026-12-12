# Práctica 5 · Correlaciones y clasificación de hospitalización por COVID-19

El equipo comparó cuatro cubos de vigilancia epidemiológica para estudiar qué variables se asocian con la hospitalización y cómo cambia la clasificación al incorporar información clínica. La práctica parte del [modelo dimensional de P3](../practica03/) y del [lattice de P4](../practica04/LEEME.txt).

## Resultados y evidencia

En las cinco evaluaciones guardadas, Random Forest sobre el cubo clínico obtuvo el mayor F1 de hospitalización (0.3181) y AUC-ROC (0.8802). Recuperó el 73.61 % de los hospitalizados. Su precisión de 20.29 % indica que aproximadamente una de cada cinco alertas correspondió a un hospitalizado. La matriz registra 15,078 positivos verdaderos y 59,244 falsas alertas.

- [Reporte PDF](reporte/Reporte_Practica_5_Equipo13.pdf) y [Word](reporte/Reporte_Practica_5_Equipo13.docx)
- [Métricas por cubo y algoritmo](resultados/metricas_modelos.csv), [matrices de confusión](resultados/matriz_confusion.csv) y [correlaciones](resultados/correlaciones_pares.csv)
- [Gráficas, arquitectura y capturas de Metabase](evidencias/)
- [Prompts de interpretación](interpretacion/). El reporte contiene la interpretación. Los archivos de respuesta de la copia de revisión solo contenían comandos de PowerShell y se excluyeron.

## Cómo interpretar la comparación

El [script de MLlib](codigo/02_ml_cubos_spark.py) utiliza la etiqueta de hospitalización, una partición aleatoria 80/20 con semilla 42 y pesos de clase calculados en entrenamiento. Se probaron cuatro regresiones logísticas y un Random Forest en el cubo clínico.

| Modelo en el cubo clínico | Precisión | Sensibilidad | F1 de hospitalización | Falsas alertas | Hospitalizados omitidos |
|---|---:|---:|---:|---:|---:|
| Regresión logística | 17.59 % | 77.72 % | 0.2869 | 74,592 | 4,563 |
| Random Forest | 20.29 % | 73.61 % | 0.3181 | 59,244 | 5,405 |

En esta prueba Random Forest produjo 15,348 falsas alertas menos y omitió 842 hospitalizaciones más. El F1 resume solo una parte de ese intercambio. La práctica compara registros de vigilancia y no valida el uso clínico prospectivo. La [P6 de transporte](../practica06/README.md) utiliza datos, objetivos y particiones diferentes.

## Reproducción

1. Carga la estrella de P3 en `covid20a23sedi` y ejecuta [01_vista_p5_ml.sql](sql/01_vista_p5_ml.sql). La vista `p5_ml.vw_dataset_ml` selecciona los tipos de paciente 1 y 2.
2. Configura Java, PySpark 3.5 y JDBC PostgreSQL 42.7.4. Define `PGPASSWORD` en el entorno local. La [prueba 00](codigo/00_test_jdbc.py) usa `localhost:5432`, usuario `postgres` y la base anterior. Los scripts 01 y 02 admiten también `PGHOST`, `PGPORT`, `PGUSER` y `PGDATABASE`.
3. Usa una copia de trabajo. Los scripts 01 y 02 escriben CSV y reemplazan tablas de resultados mediante JDBC. Desde [codigo/](codigo/) ejecuta lo siguiente.

```bash
python 00_test_jdbc.py
python 01_correlaciones_spark.py
python 02_ml_cubos_spark.py
```

4. Compara las salidas con los [resultados publicados](resultados/). El [script 03](codigo/03_integracion_llm.py) requiere Ollama local y usa `qwen2.5:7b` para interpretar los resultados. El [script 04](codigo/04_generar_graficas.py) genera figuras a partir de los CSV con NumPy y Matplotlib. Las [consultas de Metabase](sql/02_consultas_metabase.sql) permiten recrear las tarjetas.
