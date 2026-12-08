# Práctica 6 · Proyecto integrador final

**Inteligencia de demanda del transporte público de la Ciudad de México.** La unidad de análisis es un día por sistema y unidad operativa. La base histórica contiene 168,053 observaciones de seis sistemas. El equipo evaluó perfiles semanales de líneas del Metro y un pronóstico diario frente a referencias semanales.

| Producto | Archivos y alcance |
|---|---|
| Reporte final | [PDF de 22 páginas](P6_Equipo13_Reporte_Final.pdf) · [Word](P6_Equipo13_Reporte_Final.docx) |
| Acta constitutiva final | [PDF](P6_Equipo13_Acta_Constitutiva_Final.pdf) · [Word](P6_Equipo13_Acta_Constitutiva_Final.docx) |
| Datos originales | Ocho CSV de seis sistemas · [Parte 001](P6_Equipo13_Datos_Originales.zip.001) · [Parte 002](P6_Equipo13_Datos_Originales.zip.002) · [Procedencia y metadatos](../proyecto/data/metadata/) |
| Base histórica | [ZIP con CSV, estructura SQL e instrucciones de restauración](P6_Equipo13_Base_Historica.zip) |
| Código fuente | [ZIP del ETL y del modelado](P6_Equipo13_Codigo_Fuente.zip) |
| Presentación | [PowerPoint editable](P6_Equipo13_Presentacion.pptx) · [PDF de 10 diapositivas](P6_Equipo13_Presentacion.pdf) |
| Exposición | [Guion PDF](P6_Equipo13_Guion.pdf) · [Guion Word](P6_Equipo13_Guion.docx). Pendiente de incorporar la grabación MP4 de hasta siete minutos. |

## Cómo verificar la entrega

- Para abrir los datos originales, descargar ambas partes en una carpeta y abrir la parte 001 con 7-Zip. Para reconstruir el ZIP original desde Git Bash, ejecutar `cat P6_Equipo13_Datos_Originales.zip.001 P6_Equipo13_Datos_Originales.zip.002 > P6_Equipo13_Datos_Originales.zip`. SHA-256 del ZIP reconstruido: `47cc6af9615efae0ddcdac73906f000fb6f2530ef493143b9bffa2f522966ff2`.
- Para restaurar la histórica en PostgreSQL, extraer el ZIP y seguir su archivo LEEME.txt en una base vacía. El control esperado es de 150,572 filas con afluencia y 17,481 con afluencia nula.
- Consultar los [resultados de clustering del Metro](../proyecto/docs/clustering_metro_2024.md) y el [protocolo de evaluación temporal](../proyecto/docs/protocolo_arbol_afluencia.md). En los 212 días de prueba de Tren Ligero, el árbol redujo el MAE 11.18 % frente a la referencia semanal.
- La [gráfica de afluencia promedio por línea](../proyecto/docs/figuras/Afluencia_diaria_promedio_por_linea_de_metro.png) complementa las evidencias del reporte.
