# Análisis exploratorio de la afluencia multisistema

**Equipo 13 · Minería de Datos · ESCOM-IPN**

La pregunta aprobada en la Práctica 1 busca identificar los patrones temporales y operativos de la demanda de transporte público en la Ciudad de México y evaluar si permiten clasificar o estimar niveles de afluencia. Estas cuatro consultas caracterizan los patrones observados. Su utilidad predictiva se evaluará posteriormente con datos de un periodo de prueba.

## Fuente y criterio de cobertura

El análisis parte de `proyecto.hecho_afluencia_unidad_dia` en la base PostgreSQL `mineria_datos_2026b`. Cada hecho representa una fecha, un sistema y una unidad operativa. De los 168,053 hechos históricos, 70,844 pertenecen a la ventana común del 1 de enero de 2022 al 31 de julio de 2026.

Las consultas 01, 02 y 04 incluyen un total diario de sistema cuando hay registros y todas las unidades registradas ese día tienen afluencia conocida. Si alguna contiene NULL, la suma disponible es parcial y se excluye ese día. Una unidad ausente por completo exige un control distinto. La consulta 03 distingue los días con valor, con NULL y sin registro para cada unidad observada en el mes.

## 01 · Evolución mensual y cobertura

Se calculó el promedio de los totales diarios incluidos en cada mes. De las 330 combinaciones de sistema y mes, 325 tienen promedio. En los seis sistemas, el promedio de julio de 2026 fue mayor que el de enero de 2022.

| Sistema | Promedio diario en enero de 2022 | Promedio diario en julio de 2026 | Días incluidos en la ventana |
|---|---:|---:|---:|
| Cablebús | 93,955.39 | 116,663.58 | 1,673 |
| Metro | 2,276,247.42 | 3,346,183.48 | 1,673 |
| Metrobús | 896,146.55 | 1,315,224.68 | 1,673 |
| RTP | 245,384.81 | 285,261.52 | 1,522 |
| Tren Ligero | 46,057.77 | 96,603.75 | 1,673 |
| Trolebús | 138,996.29 | 411,273.00 | 1,673 |

La comparación describe los dos extremos del periodo. Para sostener que hubo crecimiento continuo habría que examinar la trayectoria intermedia y la estacionalidad. En RTP se excluyeron 151 días, repartidos en cinco meses completos: febrero y marzo de 2023, septiembre de 2024, julio de 2025 y enero de 2026. En la serie mensual, esos cinco promedios se conservan como valores ausentes.

[Consulta de evolución mensual](../sql/eda/01_evolucion_mensual_por_sistema.sql)

## 02 · Brecha entre semana y fin de semana

Dentro de cada sistema y mes se comparó el promedio diario de sábado y domingo con el de lunes a viernes. La variación porcentual se calculó como `100 × (promedio_SD − promedio_LV) / promedio_LV`. Los festivos se clasificaron según el día de la semana en que ocurrieron.

En 324 de las 325 combinaciones comparables, la afluencia diaria promedio fue menor en fin de semana. La excepción fue Cablebús en julio de 2024: promedió 96,175.09 entre semana y 104,142.38 en fin de semana, una diferencia de +8.28 %. La comparación incluyó los 23 días de lunes a viernes y los 8 de sábado y domingo.

Como control, al ponderar ambos promedios por sus respectivos días incluidos se recuperó el promedio mensual de la consulta 01, con diferencias inferiores a 0.01 por redondeo.

[Consulta de brecha mensual](../sql/eda/02_brecha_mensual_tipo_dia.sql)

## 03 · Variación por línea del Metro y servicio de RTP

Para cada unidad y mes se calculó la desviación estándar muestral de la afluencia diaria. El ranking compara unidades del mismo sistema con afluencia conocida todos los días del mes. De 1,127 observaciones de unidad y mes, 1,039 tuvieron cobertura completa. Las otras 88 correspondieron a RTP y conservaron la posición vacía.

| Sistema | Unidad con mayor dispersión absoluta | Meses en primer lugar |
|---|---|---:|
| Metro | Línea 3 | 39 |
| Metro | Línea 2 | 15 |
| Metro | Línea 1 | 1 |
| RTP | Expreso | 54 |
| RTP | S/Metro | 1 |

Julio de 2022 fue el único mes en que Línea 1 y S/Metro encabezaron sus respectivos sistemas. En julio de 2026 se reprodujo el control OLAP previo: Línea 2 ocupó el primer lugar del Metro con una desviación de 84,997.49 y Expreso encabezó RTP con 34,444.21. Ambos tuvieron 31 días con dato. Servicios Temporales tuvo 3 días con dato y 28 sin registro, por lo que quedó fuera del ranking de ese mes.

La medida expresa variación absoluta en unidades de afluencia. Para evaluar cuánto varía cada unidad respecto de su propio promedio se necesitaría una medida relativa.

[Consulta de variación por unidad](../sql/eda/03_variacion_mensual_por_unidad.sql)

## 04 · Fechas con afluencia inusual

Cada fecha se comparó con otros días del mismo sistema y del mismo día de la semana, hasta ocho semanas antes y después. Se excluyó la fecha evaluada de su propia referencia. Con los cuartiles discretos Q1 y Q3 se calculó el rango intercuartílico, RIC = Q3 − Q1. Una señal baja cae por debajo de Q1 − 1.5 × RIC y una alta supera Q3 + 1.5 × RIC. La clasificación exige al menos ocho referencias y un RIC positivo.

| Sistema | Días evaluados | Señales bajas | Señales altas | Dentro del rango |
|---|---:|---:|---:|---:|
| Cablebús | 1,673 | 142 | 12 | 1,519 |
| Metro | 1,673 | 105 | 15 | 1,553 |
| Metrobús | 1,673 | 123 | 9 | 1,541 |
| RTP | 1,522 | 64 | 6 | 1,452 |
| Tren Ligero | 1,673 | 95 | 20 | 1,558 |
| Trolebús | 1,673 | 92 | 20 | 1,561 |
| **Total** | **9,887** | **621** | **82** | **9,184** |

Las señales bajas fueron más frecuentes en los seis sistemas. Por ejemplo, el sábado 1 de enero de 2022, Cablebús registró 73,120 frente a un límite inferior de 83,285.50 calculado con ocho sábados comparables. La señal identifica una fecha para investigar. Atribuirla a un festivo, una interrupción o un cambio de cobertura requiere evidencia independiente.

[Consulta de fechas inusuales](../sql/eda/04_fechas_afluencia_inusual.sql)

## Reproducción y uso en el proyecto

Las cuatro consultas se ejecutan en DBeaver sobre la estrella cargada y conciliada. En el orden 01 a 04, las salidas esperadas tienen 330, 330, 1,127 y 9,887 filas de datos. Los CSV derivados se conservan localmente en `proyecto/data/processed/eda/`.

El patrón de fin de semana justifica probar el día de la semana como variable en el modelo de demanda. Las diferencias por sistema y unidad justifican evaluar el desempeño por grupo. Para una predicción solo puede utilizarse información disponible en el momento de estimar. Por ello, la referencia de la consulta 04, que incluye semanas posteriores a la fecha evaluada, tiene uso retrospectivo.
