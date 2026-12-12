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
| Exposición | [Guion PDF](P6_Equipo13_Guion.pdf) · [Guion Word](P6_Equipo13_Guion.docx). Modalidad presencial documentada en el acta y el guion, con 12 minutos asignados. |

## Alcance de la entrega

La exposición presencial se programó para el 8 de diciembre de 2026. El equipo trabajó con esta modalidad en sustitución del MP4 de la consigna inicial. El repositorio conserva los materiales de apoyo. La asistencia y la recepción de los archivos se acreditan por los canales del curso.

**Aclaración sobre la página 7 del reporte.** La tabla refleja el estado de P5 al redactar el documento. La [Práctica 5](../practica05/README.md) ya está publicada con reporte, código y resultados de COVID-19. Los modelos de transporte se encuentran en [proyecto/notebooks/](../proyecto/notebooks/). Los documentos y ZIP conservan su versión de entrega.

## Reconstruir los originales

Descarga las dos partes en una carpeta. En 7-Zip, abre la parte 001 con la 002 a su lado. Para obtener el ZIP único de **datos originales**, ejecuta desde esa carpeta en Git Bash o Linux lo siguiente.

```bash
cat P6_Equipo13_Datos_Originales.zip.001 P6_Equipo13_Datos_Originales.zip.002 > P6_Equipo13_Datos_Originales.zip
sha256sum P6_Equipo13_Datos_Originales.zip
unzip -t P6_Equipo13_Datos_Originales.zip
```

| Paquete | SHA-256 esperado |
|---|---|
| Datos originales reconstruidos | `47cc6af9615efae0ddcdac73906f000fb6f2530ef493143b9bffa2f522966ff2` |
| Base histórica | `c36772c6ba395d9b9d055c5ed00745f37d12ca72d9ac953d6284a2306645d4ac` |
| Código fuente | `c72114e07cd03adb7f61f41c9971a9a3add30a61143f6f55c1bbcedb5dca2e02` |

El ZIP reconstruido contiene ocho CSV en seis carpetas. Comprueba cada archivo con los [manifiestos](../proyecto/data/metadata/README.md). En Classroom se deben conservar como adjuntos separados los datos originales, la base histórica, el código, la presentación y los documentos solicitados. Las dos partes de GitHub forman un solo paquete de originales.

## Restaurar la histórica en PostgreSQL

Extrae los cuatro archivos del ZIP de la base en el mismo directorio. Abre la terminal allí. Sustituye los nombres de usuario y base por los de una base vacía ya creada.

```bash
psql -X -v ON_ERROR_STOP=1 -U USUARIO -d BASE_VACIA -f restaurar.sql
```

Espera **168,053 filas**, 150,572 con afluencia, 17,481 sin afluencia y seis sistemas. La clave primaria es `(fecha, sistema, unidad_operativa)`. El [control SQL](../proyecto/sql/README.md) permite comprobar también la ventana común. Para reconstruir el ETL desde los originales utiliza otra base.

## Reproducir los modelos

Extrae el ZIP de código en una carpeta independiente y sigue `LEEME_ENTREGA.txt` y la [guía de ejecución](../proyecto/README.md). Las tres muestras y el directorio `proyecto/sql/modelado/` se distribuyen dentro de ese ZIP. Los README incluidos en el paquete corresponden al corte de entrega del código, `cace491`.

- [Agrupamiento](../proyecto/docs/clustering_metro_2024.md) · 4,392 filas del Metro, dos grupos de seis líneas y silueta de 0.5193. Véase también la [gráfica por línea](../proyecto/docs/figuras/Afluencia_diaria_promedio_por_linea_de_metro.png).
- [Pronóstico](../proyecto/docs/protocolo_arbol_afluencia.md) · 60,683 filas hasta 2025 y 9,262 de prueba. En los 212 días de Tren Ligero el árbol redujo el MAE 11.18 % frente a la referencia semanal. Los otros cinco sistemas utilizaron sus referencias.
