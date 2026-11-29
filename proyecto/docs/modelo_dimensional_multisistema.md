# Modelo dimensional de afluencia diaria multisistema

**Proyecto:** Inteligencia de demanda de los principales sistemas de transporte público de la Ciudad de México  
**Equipo:** 13 · ESCOM-IPN · Minería de Datos · 2026-B  
**Estado:** Diseño lógico aprobado. Creación, carga y validación de la estrella pendientes.

## 1. Propósito

La pregunta de minería aprobada en la Práctica 1 es:

> ¿Qué patrones temporales y operativos caracterizan la demanda de los principales sistemas de transporte público de la Ciudad de México y en qué medida dichos patrones pueden utilizarse para clasificar o estimar niveles de afluencia?

La estrella permitirá explorar la primera parte de la pregunta mediante consultas OLAP por fecha, sistema y unidad operativa. También conservará las observaciones diarias y su calidad para la evaluación posterior de modelos de clasificación o estimación.

## 2. Fuente y granularidad

La fuente de la tabla de hechos será `proyecto.afluencia_diaria_historica`, en la base PostgreSQL `mineria_datos_2026b`.

**Una fila de hechos representa una unidad operativa de un sistema de transporte en una fecha.** La fila se conserva incluso cuando su afluencia es desconocida. Su clave de negocio es `(fecha, sistema, unidad_operativa)`.

El corte histórico validado contiene **168,053 claves**. De ellas, **70,844** pertenecen a la ventana común del **2022-01-01 al 2026-07-31** y **97,209** corresponden a fechas fuera de ese intervalo. La tabla `proyecto.afluencia_diaria_multisistema` servirá como control independiente de la ventana común. La carga de hechos utilizará únicamente la histórica para evitar duplicaciones.

## 3. Esquema en estrella

```mermaid
erDiagram
    DIM_FECHA ||--o{ HECHO_AFLUENCIA_UNIDAD_DIA : fecha
    DIM_UNIDAD_OPERATIVA ||--o{ HECHO_AFLUENCIA_UNIDAD_DIA : unidad
    DIM_ESTADO_CALIDAD ||--o{ HECHO_AFLUENCIA_UNIDAD_DIA : calidad

    HECHO_AFLUENCIA_UNIDAD_DIA {
        date fecha_id PK, FK
        int unidad_id PK, FK
        int calidad_id FK
        numeric afluencia
    }
```

| Tabla | Qué representa y qué conserva |
|---|---|
| `proyecto.dim_fecha` | Una fila por fecha del calendario histórico. Permite agrupar por año, trimestre, mes y día de la semana, y distinguir lunes a viernes de sábado y domingo. |
| `proyecto.dim_unidad_operativa` | Una fila por par único `(sistema, unidad_operativa)`, identificado mediante `unidad_id`. Conserva el sistema, el nombre de la unidad, su tipo y `origen_unidad_operativa`. |
| `proyecto.dim_estado_calidad` | Una fila por código de calidad admitido en la histórica, con su significado. Permite explicar la condición de cada medida y auditar las causas de afluencia desconocida. |
| `proyecto.hecho_afluencia_unidad_dia` | Una fila por `(fecha_id, unidad_id)`, con referencia obligatoria a su estado de calidad. La medida `afluencia` conserva el tipo `NUMERIC(20,13)` y admite `NULL`. |

### Identidad y procedencia de la unidad

| Sistemas | Unidad operativa | Procedencia |
|---|---|---|
| Metro, Metrobús, Cablebús y Trolebús | Línea | `FUENTE` |
| RTP | Servicio | `FUENTE` |
| Tren Ligero | `Sistema completo` | `DERIVADA_CONSTANTE` |

Por ejemplo, `(Metro, Línea 1)` y `(Metrobús, Línea 1)` tendrán distintos `unidad_id`. Esto permite consultar una línea específica o agrupar todas las unidades de un sistema. Los detalles de estación y tipo de pago se conservan en sus fuentes específicas, a su granularidad original.

## 4. Reglas para interpretar afluencia y cobertura

- **Cero observado.** Una afluencia de `0` es un valor conocido y participa en los conteos y promedios.
- **Afluencia desconocida.** Una afluencia `NULL` conserva su estado de calidad. El cálculo de la suma conocida considera únicamente los valores observados.
- **Suma parcial.** Si existen unidades registradas con dato y otras con `NULL`, se reportan la suma conocida, el número de unidades con dato y el número de unidades registradas.
- **Sin dato.** Si todas las afluencias del grupo son `NULL`, la suma conocida también se reporta como `NULL`.
- **Total completo del sistema.** Esta etiqueta requiere evidencia de cuáles eran las unidades esperadas para el sistema y la fecha, que todas estén representadas y que todas tengan afluencia conocida. Cuando solo se puede verificar lo registrado, se utiliza la etiqueta «afluencia de las unidades registradas».
- **Comparación entre sistemas.** Para comparar los seis sistemas se utiliza la ventana común validada y se informa la cobertura efectiva. Una fecha fuera de la cobertura de una fuente no demuestra demanda cero.

**Ejemplo ilustrativo.** En un día, tres servicios registrados de RTP tienen afluencias de `1,200`, `800` y `NULL`. El reporte indicaría: **afluencia conocida de 2,000; suma parcial; 2 de 3 servicios registrados con dato (66.7 %); total del sistema sin determinar**.

## 5. Preguntas OLAP que debe responder

1. **¿Cómo cambia la afluencia diaria promedio de cada sistema entre lunes a viernes y fines de semana en la ventana común?** Primero se obtiene la afluencia por sistema y día. Después se promedian los días comparables en cada grupo y se informa cuántos se incluyeron. Así, los días con más unidades registradas no adquieren más peso en el promedio.
2. **¿Qué líneas de Metro o servicios de RTP presentan mayor variación diaria dentro de un mes?** Se compara la desviación estándar de la afluencia diaria entre unidades del mismo sistema, indicando el mes y el número de días con valor conocido. Se requieren al menos dos días con dato para calcular la desviación estándar muestral.

## 6. Criterios de aceptación de la implementación

Los siguientes valores corresponden al corte histórico validado y serán la referencia para aceptar la estrella.

| Control | Resultado esperado |
|---|---|
| Volumen y unicidad | 168,053 hechos y 168,053 claves distintas al reconstruir `(fecha, sistema, unidad_operativa)`. |
| Integridad dimensional | Cada hecho se relaciona con exactamente una fecha, una unidad operativa y un estado de calidad. |
| Conciliación fila por fila | Por cada uno de los seis sistemas: 0 claves faltantes, 0 sobrantes y 0 diferencias de afluencia, estado de calidad o procedencia frente a la histórica. La comparación debe distinguir `NULL` de cero. |
| Valores conocidos y desconocidos | 150,572 hechos con afluencia conocida y 17,481 con `NULL`. |
| Motivos de los valores desconocidos | Metrobús: 17,227 `SIN_DATO_PREVIO_AL_PRIMER_VALOR`. Metro: 31 `COLISION`. RTP: 92 `COLISION` y 131 `AFLUENCIA_INCOMPLETA`. |
| Ventana común | 70,844 hechos entre el 2022-01-01 y el 2026-07-31, con las mismas claves, medidas, estados de calidad y procedencias que la integración común validada. |

Las reglas de origen y los resultados de la carga histórica están documentados en [Base histórica multisistema](base_historica_multisistema.md). Sus scripts de referencia se encuentran en [SQL de integración histórica](../sql/integration/historico/).