# Minería de Datos · Equipo 13

**Inteligencia de demanda de los principales sistemas de transporte público de la Ciudad de México**

ESCOM · Instituto Politécnico Nacional · Licenciatura en Ciencia de Datos · 5AV1 · 2026-B · Profesor Roberto Zagal

[Entrega final](practica06/README.md) · [Reporte PDF](practica06/P6_Equipo13_Reporte_Final.pdf) · [Presentación](practica06/P6_Equipo13_Presentacion.pdf) · [Guía técnica](proyecto/README.md) · [Reproducción en PostgreSQL](proyecto/sql/README.md)

## ¿Qué encontramos?

Las líneas 2 y 3 del Metro fueron las más concurridas de 2024. Los sábados, la Línea 2 conservó el **98.7 %** de su promedio diario anual y la Línea 3, el **81.0 %**. Conocer el volumen total de una línea deja abierta una pregunta importante para la planeación del servicio. ¿Cómo cambia su demanda durante la semana?

El equipo integró ocho archivos de la Secretaría de Movilidad de la CDMX en una base de seis sistemas. La integración, el esquema en estrella, las consultas OLAP y los dos análisis de minería están implementados. La [práctica 6](practica06/README.md) reúne los archivos de entrega y el guion de la exposición presencial. La recepción y calificación en Classroom se verifican por separado.

| Pregunta | Resultado | Evidencia |
|---|---|---|
| ¿Qué podemos comparar? | La histórica contiene 168,053 claves únicas. De ellas, 70,844 pertenecen al periodo común de enero de 2022 a julio de 2026. | [Cobertura y calidad por sistema](proyecto/data/README.md) |
| ¿Qué pasa el fin de semana? | La afluencia media bajó en 324 de 325 combinaciones comparables de sistema y mes. La excepción fue Cablebús en julio de 2024. | [Exploración y criterios de inclusión](proyecto/docs/analisis_exploratorio_multisistema.md) |
| ¿Qué líneas siguen ritmos parecidos? | K-means agrupó las 12 líneas del Metro en dos conjuntos de seis. Los sábados conservaron en promedio 79.7 % y 96.9 % de su nivel diario anual. | [Perfiles semanales de 2024](proyecto/docs/clustering_metro_2024.md) |
| ¿Cuándo conviene usar el árbol? | En Tren Ligero, el error absoluto medio bajó de 15,312.84 a 13,600.80 en 212 días de prueba. Para los demás sistemas se eligieron referencias semanales en validación. | [Evaluación por sistema](proyecto/docs/protocolo_arbol_afluencia.md) |

![Afluencia media de cada día respecto del promedio diario anual de las líneas de cada grupo](proyecto/docs/figuras/perfiles_semanales_metro_2024.png)

## Pregunta, hipótesis y objetivos

> ¿Qué patrones temporales y operativos caracterizan la demanda de los principales sistemas de transporte público de la Ciudad de México y en qué medida dichos patrones pueden utilizarse para clasificar o estimar niveles de afluencia?

Las fuentes difieren en cobertura y detalle. Sumar una serie simple y su desglose duplicaría parte de la demanda. Para comparar los sistemas definimos una fila por **fecha, sistema y unidad operativa**. La unidad es una línea en Metro, Metrobús, Cablebús y Trolebús, un servicio en RTP y el sistema completo en Tren Ligero.

La hipótesis plantea que el calendario y la unidad operativa distinguen perfiles de demanda. El objetivo general fue identificar esos patrones y evaluar su utilidad para estimar la afluencia con un día de anticipación.

1. Integrar las fuentes sin perder la procedencia ni confundir una afluencia desconocida con cero. Conciliar la histórica con la estrella por clave, valor, calidad y origen.
2. Comparar perfiles semanales de las 12 líneas con los 366 días de 2024. Evaluar agrupaciones de dos a cuatro grupos.
3. Seleccionar el método con menor error por sistema en 2025 y probar la decisión en enero–julio de 2026.

La mejora del **11.18 %** corresponde a Tren Ligero durante esa prueba retrospectiva. Para aplicar el modelo en operación habría que verificar cuándo se publica cada dato usado como antecedente. Los perfiles describen líneas completas y no permiten atribuir los cambios a una estación, alcaldía o causa específica.

## Cómo revisar el proyecto

| Si quieres… | Empieza aquí |
|---|---|
| Revisar los entregables y comprobar los ZIP | [Índice de P6 y controles de integridad](practica06/README.md) |
| Ejecutar los dos notebooks con las muestras incluidas | [Guía de modelado y evaluación](proyecto/README.md) |
| Reconstruir las tablas desde los originales | [Manifiestos](proyecto/data/metadata/README.md) y [orden de ejecución SQL](proyecto/sql/README.md) |
| Examinar el tablero y las consultas | [Reporte y anexos](practica06/P6_Equipo13_Reporte_Final.pdf), [modelo dimensional](proyecto/docs/modelo_dimensional_multisistema.md) y [consultas OLAP](proyecto/sql/olap/) |

## Prácticas del semestre

Las carpetas de prácticas conservan entregas de cada etapa. El directorio [proyecto/](proyecto/) contiene el trabajo acumulado de transporte. Las prácticas 2 a 5 trabajan con vigilancia de COVID-19 en una base independiente. Al integrador se trasladaron los métodos de preparación, análisis y evaluación.

| Práctica | Trabajo y guía | Evidencia |
|---|---|---|
| [1 · Planteamiento](practica01/00_README_PRIMERO.txt) | Fuentes del Metro, calidad y visualización en Tableau | [Reporte](practica01/07_Reporte/Practica01_Reporte_Inteligencia_Demanda_2026-B.pdf) |
| [2 · Preparación](practica02/README.md) | Ingesta, tipado, consolidación y exploración de COVID-19 | [Reporte](practica02/reporte/Reporte_Practica_2_Equipo13.pdf) |
| [3 · Modelo dimensional](practica03/README.md) | ETL y estrella de vigilancia en PostgreSQL | [Reporte](practica03/reporte/Practica_3_Equipo_13.pdf) |
| [4 · Lattice y OLAP](practica04/LEEME.txt) | Ocho cubos y tablero en Metabase | [Reporte](practica04/reporte/Practica_4_Equipo_13.pdf) |
| [5 · Spark y MLlib](practica05/README.md) | Correlaciones y clasificación de hospitalización | [Reporte](practica05/reporte/Reporte_Practica_5_Equipo13.pdf) |
| [6 · Integrador](practica06/README.md) | Demanda del transporte público de la CDMX | [Reporte](practica06/P6_Equipo13_Reporte_Final.pdf) |

## Equipo y defensa técnica

| Integrante | Responsabilidad principal | Pregunta que debe poder defender el equipo |
|---|---|---|
| Navarrete Flores Yariel | Coordinación, análisis e integración de entregables | ¿Qué decisión ayuda a tomar el análisis y hasta dónde llega la evidencia? |
| Nava Villar Eric | ETL, base histórica y arquitectura | ¿Cómo se evita el doble conteo y por qué se conservan 17,481 valores nulos? |
| Uribe Sánchez Edén | OLAP, modelado y visualización | ¿Por qué se eligió el árbol para un solo sistema y cómo se reservó la prueba? |

Cada integrante debe poder rastrear un resultado desde los [datos de origen](proyecto/data/metadata/) hasta el código y explicar las decisiones del equipo. El [acta](practica06/P6_Equipo13_Acta_Constitutiva_Final.pdf) delimita el alcance y el [guion](practica06/P6_Equipo13_Guion.pdf) distribuye la exposición.

## Mantenimiento del repositorio

- Partir de `main` actualizada y trabajar en una rama descriptiva como `docs/guia-reproduccion`. Usar commits acotados y abrir un pull request con alcance, motivos, pruebas y archivos afectados.
- Revisar el cambio y resolver conversaciones antes de integrar. La [regla de protección de main](https://github.com/YarielNavarreteFlores/mineria-datos-equipo13/rules/24264834) exige pull request y resolución de conversaciones. El mínimo configurado de aprobaciones es cero. Evitar reescribir el historial compartido.
- Preservar los paquetes de entrega. Mantener fuera de Git las copias de trabajo de los datos, credenciales, archivos de entorno locales y respaldos personales. Usar rutas relativas y documentar entradas, versiones, semillas y resultados esperados.
- Para una nueva fuente, registrar procedencia, SHA-256 y contrato. Para una transformación, comparar conteos y claves. Para un modelo, documentar la partición, la referencia, las métricas y las limitaciones. Actualizar la guía correspondiente y comprobar sus enlaces.
- Ante una diferencia de requisitos, consultar la indicación vigente del profesor. El [README anterior](https://github.com/YarielNavarreteFlores/mineria-datos-equipo13/blob/9041e65f5670f48defc3c2134372b02bc3ff4831/README.md) conserva la bitácora de las seis iteraciones, las convenciones completas de Git y las listas de revisión del semestre.
