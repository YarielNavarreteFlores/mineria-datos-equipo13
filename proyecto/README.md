# Inteligencia de demanda del transporte público de la CDMX

[Inicio](../README.md) · [Paquetes y reporte de P6](../practica06/README.md) · [Datos](data/README.md) · [Guía SQL](sql/README.md)

## Cómo reproducir los resultados

**Para ejecutar los modelos** basta con el [ZIP de código](../practica06/P6_Equipo13_Codigo_Fuente.zip). Incluye los dos notebooks, las tres muestras de entrada y las instrucciones de reproducción. Los CSV de trabajo no se descargan al clonar la rama principal.

1. Extrae el ZIP en una carpeta independiente. Desde esa carpeta ejecuta `git init` una vez para que ambos notebooks localicen la raíz por el directorio `.git`. Si trabajas sobre un clon, copia solo el contenido de `proyecto/data/processed/` del ZIP en la misma ruta del clon y omite ese comando.
2. En el entorno de Python que usarás como kernel, ejecuta `python -m pip install pandas matplotlib scikit-learn ipykernel`. Abre la carpeta en VS Code con Jupyter o en JupyterLab y selecciona ese entorno.
3. Ejecuta cada notebook desde la primera celda con un kernel limpio. El de agrupamiento vuelve a generar la figura de perfiles en `proyecto/docs/figuras/`. La comparación usa grupos de líneas, ya que el número asignado a cada grupo puede intercambiarse.
4. Si faltan muestras, consulta la [ruta de exportación desde PostgreSQL](sql/README.md). El archivo `LEEME_ENTREGA.txt` del ZIP explica cómo comparar las exportaciones.

| Notebook | Entrada relativa a `proyecto/data/processed/` | Control esperado |
|---|---|---|
| [Perfiles del Metro](notebooks/clustering_metro_2024.ipynb) | `clustering_metro/metro_linea_dia_2024.csv` | 4,392 líneas-día, 12 perfiles, dos grupos de seis |
| [Pronóstico diario](notebooks/arbol_afluencia_diaria.ipynb) | `modelado/afluencia_modelado_train_validacion.csv` | 45,041 filas de entrenamiento y 15,642 de validación |
| [Prueba temporal](notebooks/arbol_afluencia_diaria.ipynb) | `modelado/afluencia_modelado_prueba_2026.csv` | 9,262 filas evaluadas, 212 de Tren Ligero |

**Para consultar la histórica** restaura el [respaldo de P6](../practica06/README.md) en una base vacía. **Para reconstruir el ETL** usa otra base vacía, los ocho CSV originales y la [secuencia de scripts](sql/README.md). El respaldo contiene la tabla histórica. Las capas intermedias, la ventana común y la estrella se construyen con sus propios scripts.

## Decisiones y evidencias por fase de CRISP-DM

| Fase | Decisión del equipo | Comprobación |
|---|---|---|
| Comprensión del problema | Comparar ritmos semanales y evaluar un pronóstico a un día por unidad operativa. | [Pregunta y objetivos](../README.md) y [acta](../practica06/P6_Equipo13_Acta_Constitutiva_Final.pdf) |
| Comprensión de los datos | Identificar cobertura, detalle y procedencia de ocho recursos de seis sistemas. | [Manifiestos y contratos](data/metadata/README.md) |
| Preparación | Inspeccionar, cargar, tipar y homologar cada sistema. Integrar por fecha, sistema y unidad. | [Compatibilidad](docs/checkpoint_multisistema_final.md), [integración](docs/integracion_fisica_multisistema.md) e [histórica](docs/base_historica_multisistema.md) |
| Modelado | Construir perfiles relativos para el Metro y ajustar un árbol de regresión con los seis sistemas. | [Notebooks](notebooks/) |
| Evaluación | Comparar siluetas y seleccionar el método por sistema con el error de 2025. Reservar enero–julio de 2026 para la prueba. | [Agrupamiento](docs/clustering_metro_2024.md) y [protocolo temporal](docs/protocolo_arbol_afluencia.md) |
| Comunicación | Presentar resultados en Metabase, el reporte, las diapositivas y el guion presencial. | [Entrega académica](../practica06/README.md) |

## De los originales al tablero

Los [scripts Python](etl/) inspeccionan los CSV y generan manifiestos. PostgreSQL ejecuta la ingesta y las transformaciones. La [estrella](docs/modelo_dimensional_multisistema.md) conserva 168,053 hechos relacionados con las dimensiones de fecha, unidad y estado de calidad. La dimensión de unidad identifica también al sistema. Una línea llamada «Línea 1» puede aparecer en varios sistemas.

Para comparar periodos se usan las 70,844 filas de la ventana común. Los totales diarios del [análisis exploratorio](docs/analisis_exploratorio_multisistema.md) exigen afluencia conocida en todas las unidades registradas ese día. En RTP se excluyeron 151 días. Una unidad sin registro exige revisar la cobertura por separado. Las [consultas OLAP](sql/olap/) y los anexos del [reporte](../practica06/P6_Equipo13_Reporte_Final.pdf) permiten contrastar las cifras del tablero.

## Resultados y límites

### Perfiles de las líneas del Metro

En 2024 las líneas 2, 3 y B concentraron el 43.79 % de los accesos del Metro. Para comparar el ritmo semanal, cada media por día de la semana se dividió entre la media diaria anual de su línea. Las 4,392 observaciones se resumen en **12 perfiles con siete variables**.

K-means usó 50 inicializaciones y semilla 42. La silueta media fue 0.5193 para dos grupos, 0.4620 para tres y 0.4610 para cuatro. La mayor separación entre los dos perfiles se observó el sábado.

| Líneas | Sábado | Domingo |
|---|---:|---:|
| 3, 5, 6, 7, 9 y 12 | 79.7 % | 51.9 % |
| 1, 2, 4, 8, A y B | 96.9 % | 63.7 % |

Los índices son promedios de las proporciones de cada línea. El análisis describe 2024. Para evaluar estabilidad se necesitaría repetirlo con otro año completo.

### Pronóstico de afluencia a un día

El árbol utiliza sistema, unidad, día de la semana, mes y rezagos de 7, 14, 21 y 28 días. Se entrenó con datos de 2022–2024, profundidad máxima 8, mínimo de 30 observaciones por hoja y semilla 42. En 2025 solo Tren Ligero mejoró frente a su referencia, con una reducción del error absoluto medio (MAE) de 4.16 %.

Tras elegir el método por sistema se reajustó el árbol con las 60,683 filas hasta 2025. En enero–julio de 2026 se evaluaron 9,262 de 9,320 filas con afluencia conocida (99.38 %). Faltó el antecedente semanal en 44 observaciones de RTP y 14 de Trolebús.

| Sistema | Regla aplicada en prueba | MAE |
|---|---|---:|
| Cablebús | Afluencia de siete días antes | 4,493.07 |
| Metro | Afluencia de siete días antes | 23,660.48 |
| Metrobús | Mediana de los rezagos semanales disponibles | 18,749.18 |
| RTP | Afluencia de siete días antes | 8,523.81 |
| Tren Ligero | Árbol de regresión | 13,600.80 |
| Trolebús | Afluencia de siete días antes | 3,432.83 |

En los 212 días de Tren Ligero, la referencia semanal obtuvo un MAE de 15,312.84. El árbol lo redujo **11.18 %**. Las demás filas muestran el error de las referencias elegidas en 2025. La prueba supone que las afluencias pasadas ya estaban publicadas al emitir cada pronóstico. Para utilizarlo en operación hay que comprobar ese supuesto.

[Bitácora técnica de las iteraciones anteriores](https://github.com/YarielNavarreteFlores/mineria-datos-equipo13/blob/9041e65f5670f48defc3c2134372b02bc3ff4831/proyecto/README.md)
