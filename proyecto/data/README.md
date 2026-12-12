# Datos de afluencia · Seis sistemas de la CDMX

[Proyecto](../README.md) · [Manifiestos y contratos](metadata/README.md) · [Secuencia SQL](../sql/README.md) · [Descarga de P6](../../practica06/README.md)

## Qué contiene cada carpeta

| Ubicación | Contenido y uso |
|---|---|
| `raw/` | Destino local de los ocho CSV del ZIP de originales. Extrae las seis carpetas directamente aquí. Por ejemplo, la ruta de Metro Simple debe ser `proyecto/data/raw/metro/datos_metro_simple_raw.csv`. |
| [metadata/](metadata/) | Procedencia, manifiestos, inspecciones y referencias a diccionarios. Contrasta los SHA-256 antes de procesar los datos. |
| `clean/` | Espacio para exportaciones justificadas. Las tablas de preparación, tipado y limpieza residen en PostgreSQL. |
| `processed/` | Muestras derivadas para los notebooks. El [ZIP de código](../../practica06/P6_Equipo13_Codigo_Fuente.zip) incluye un CSV de Metro en `clustering_metro/` y dos CSV para el árbol en `modelado/`. |

Un clon de Git contiene la estructura de trabajo. Los archivos de P6 permiten recuperar los datos del corte exacto. Conserva los originales sin cambios de codificación, filas, nombres o formato. Guarda las transformaciones por separado.

## Cobertura de la tabla histórica

Cada fila de `proyecto.afluencia_diaria_historica` corresponde a una fecha, un sistema y una unidad operativa. Las fechas extremas describen cada sistema. La cobertura de cada línea o servicio puede variar dentro del periodo.

| Sistema | Unidad | Desde | Hasta | Filas | Con afluencia | Sin afluencia | Ventana común |
|---|---|---|---|---:|---:|---:|---:|
| Metro | Línea | 2010-01-01 | 2026-07-31 | 72,672 | 72,641 | 31 | 20,076 |
| Metrobús | Línea | 2005-07-26 | 2026-09-30 | 54,159 | 36,932 | 17,227 | 11,711 |
| RTP | Servicio | 2022-01-01 | 2026-09-30 | 13,800 | 13,577 | 223 | 13,382 |
| Cablebús | Línea | 2022-01-01 | 2026-09-30 | 3,986 | 3,986 | 0 | 3,803 |
| Trolebús | Línea | 2022-01-01 | 2026-10-31 | 21,671 | 21,671 | 0 | 20,199 |
| Tren Ligero | Sistema completo | 2022-01-01 | 2026-10-31 | 1,765 | 1,765 | 0 | 1,673 |
| **Total** | | | | **168,053** | **150,572** | **17,481** | **70,844** |

La [ventana común](../docs/integracion_fisica_multisistema.md) abarca 1,673 fechas del 1 de enero de 2022 al 31 de julio de 2026. Sus 70,844 claves en `proyecto.afluencia_diaria_multisistema` ya forman parte de la [histórica](../docs/base_historica_multisistema.md). Sumar ambas tablas duplicaría esas observaciones.

## Cómo se integraron las fuentes

- Para Metro se agregan las estaciones de la serie simple por fecha y línea. La serie simple de Metrobús ya tiene ese nivel de detalle. Los desgloses se usan para contrastar totales en fechas comparables.
- Para RTP y Trolebús se esperan tres componentes de pago por clave. Para Cablebús y Tren Ligero se esperan dos. La [carga histórica](../sql/integration/historico/06_carga_inicial_historica.sql) comprueba componentes, colisiones y valores disponibles.
- El campo `origen_unidad_operativa` vale `FUENTE` en cinco sistemas. En Tren Ligero vale `DERIVADA_CONSTANTE` porque el equipo asignó la unidad «Sistema completo». La medida se guarda como `numeric(20,13)` para conservar decimales.

## Por qué hay 17,481 valores nulos

| Sistema | Estado de calidad | Claves | Criterio |
|---|---|---:|---|
| Metrobús | `SIN_DATO_PREVIO_AL_PRIMER_VALOR` | 17,227 | Fechas anteriores al primer valor conocido de la línea. |
| Metro | `COLISION` | 31 | Claves afectadas por los registros de Oceanía, Línea B, en diciembre de 2020. |
| RTP | `COLISION` | 92 | Más de una fila compite por la misma clave de componente. |
| RTP | `AFLUENCIA_INCOMPLETA` | 131 | Faltan valores necesarios para obtener el total. |

Las 223 claves restringidas de la ventana común corresponden a RTP. Se conserva cada clave y el motivo de la ausencia. Un cero observado se incluye en el promedio. Un `NULL` representa una cantidad desconocida. Para totales por sistema, revisar tanto los valores nulos como los días sin registro antes de comparar periodos.

[Detalle de las inspecciones originales por sistema](https://github.com/YarielNavarreteFlores/mineria-datos-equipo13/blob/9041e65f5670f48defc3c2134372b02bc3ff4831/proyecto/data/README.md)
