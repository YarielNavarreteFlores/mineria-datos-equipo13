# Minería de Datos — Equipo 13

> **Documento maestro operativo del semestre**
> Licenciatura en Ciencia de Datos · ESCOM · Instituto Politécnico Nacional
> Unidad de Aprendizaje: **Minería de Datos** · Periodo **2026-B**

---

## 0. Propósito de este README

Este archivo es la **fuente central de contexto, operación y coordinación del Equipo 13** durante el semestre.

Su objetivo es que cualquier integrante pueda responder, sin depender de mensajes dispersos o conocimiento informal, las siguientes preguntas:

- ¿Qué problema estamos resolviendo?
- ¿Cuál es la pregunta de minería y la hipótesis de trabajo?
- ¿Qué se ha completado y qué sigue pendiente?
- ¿Qué datos utilizamos y cómo se deben manejar?
- ¿Cuál es la arquitectura técnica del proyecto?
- ¿Cómo se relacionan las prácticas con el proyecto semestral?
- ¿Qué herramientas son oficiales o previstas?
- ¿Qué reglas de calidad seguimos?
- ¿Cómo trabajamos con Git y GitHub?
- ¿Cómo se aprueba un cambio?
- ¿Qué significa que una tarea esté realmente terminada?
- ¿Qué entregables finales debemos preparar?
- ¿Qué decisiones debemos poder defender técnicamente?

Este README debe mantenerse actualizado durante todo el semestre. Si una instrucción del profesor cambia el alcance, una fuente de datos, una práctica, una técnica o un entregable, el cambio debe reflejarse aquí mediante un Pull Request.

### Estado ejecutivo vigente

**Proyecto:** Inteligencia de demanda de los principales sistemas de transporte público de la Ciudad de México.

**Metodología principal:** CRISP-DM.

**Prácticas recientes:** [P5 · Correlaciones y clasificación COVID-19](practica05/) y [P6 · Entrega del proyecto de transporte](practica06/). La P6 incluye acta, reporte, datos, código, presentación y guion. Falta incorporar el video MP4.

**Estado actual:** El Equipo 13 completó la integración histórica de los seis sistemas, validó el esquema en estrella y documentó los resultados de las consultas OLAP y del análisis exploratorio.

| Etapa | Resultado validado | Evidencia |
|---|---|---|
| Base histórica | 168,053 observaciones diarias por sistema y unidad operativa. De ellas, 150,572 tienen afluencia conocida y 17,481 conservan `NULL`. | [Cobertura, calidad y procedencia](proyecto/docs/base_historica_multisistema.md) |
| Modelo dimensional y OLAP | La estrella conserva los 168,053 hechos. La conciliación por sistema dio cero claves faltantes o sobrantes y cero diferencias de afluencia, calidad o procedencia. | [Diseño y validación de la estrella](proyecto/docs/modelo_dimensional_multisistema.md) |
| Análisis exploratorio | Cuatro consultas describen la evolución mensual, la brecha por tipo de día, la variación por unidad y las fechas con afluencia inusual. Usan la ventana común del 1 de enero de 2022 al 31 de julio de 2026, cuyas 70,844 observaciones ya están incluidas en la histórica. | [Hallazgos y criterios de cobertura](proyecto/docs/analisis_exploratorio_multisistema.md) |
| Clustering de líneas del Metro | Se analizaron 4,392 observaciones de 2024. K-means agrupó las 12 líneas en dos perfiles semanales de seis líneas cada uno. La mayor diferencia se observó el sábado. | [Resultados, figura y reproducción](proyecto/docs/clustering_metro_2024.md) |

**Modelado predictivo:** el equipo completó la validación de 2025 y la
prueba retrospectiva de enero a julio de 2026. En Tren Ligero, el árbol
redujo el error absoluto medio en 11.18 % frente a la referencia semanal
durante los 212 días de prueba. Los otros cinco sistemas utilizaron las
referencias elegidas en validación.
[Protocolo y resultados por sistema](proyecto/docs/protocolo_arbol_afluencia.md)

**Baseline técnico validado:** STC Metro.

**Pipeline vigente por sistema:**

```text
RAW → STAGING → PERFILADO → TYPED → CLEAN → VALIDACIÓN
```

Las iteraciones individuales actualmente validadas son:

```text
Metro
Metrobús
RTP
Cablebús
Trolebús
Tren
```

---

### Iteración 1 — STC Metro

**Estado: VALIDADA.**

Resultados principales:

- Metro Simple: 1,180,920 registros.
- Metro Desglosada: 1,192,230 registros.
- Pérdida entre STAGING, TYPED y CLEAN: 0 registros.
- Metro permanece como baseline técnico.
- Metro Simple conserva 31 grupos conocidos de colisión.
- Las colisiones corresponden a 62 filas de Línea B — Oceanía durante diciembre de 2020.
- Los ceros se conservan.
- Los outliers se conservan.
- Las colisiones se conservan.

Pipeline validado mediante:

```text
proyecto/sql/quality/metro/06_validacion_metro.sql
```

Contrato:

```text
proyecto/docs/contrato_datos_metro.md
```

---

### Iteración 2 — Metrobús

**Estado: VALIDADA.**

Metrobús completó:

```text
RAW
↓
STAGING
↓
PERFILADO
↓
TYPED
↓
CLEAN
↓
VALIDACIÓN
```

Resultados principales:

- Metrobús Simple: 54,159 registros.
- Metrobús Desglosada: 29,386 registros.
- Pérdida STAGING → TYPED → CLEAN: 0.
- Granularidad Simple: `fecha × linea`.
- Granularidad Desglosada: `fecha × linea × tipo_pago`.
- 17,227 valores históricos `NaN` en Simple.
- Los `NaN` se representan como `NULL` desde TYPED.
- `NULL ≠ 0`.
- 57 valores decimales preservados mediante `NUMERIC` en cada recurso.
- 0 duplicados exactos.
- 0 colisiones.
- 7 líneas lógicas homologadas.
- 3,000 posibles outliers IQR en Simple.
- 1,090 posibles outliers IQR en Desglosada.
- Los outliers se conservan.

Reconciliación interna Simple ↔ Desglosada:

```text
Periodo:
2021-01-01 → 2026-09-30

Claves comparables:       14,693
Coincidencias exactas:    14,693
Diferencias:                   0
```

Pipeline:

```text
proyecto/sql/quality/metrobus/06_validacion_metrobus.sql
```

Contrato:

```text
proyecto/docs/contrato_datos_metrobus.md
```

Checkpoint:

```text
proyecto/docs/checkpoint_metrobus.md
```

---

### Checkpoint Metro ↔ Metrobús

**Estado: APROBADO CON RESTRICCIONES.**

Este checkpoint estableció inicialmente:

```text
fecha × sistema × linea
```

como granularidad multisistema preliminar para Metro y Metrobús.

Ventana evaluada:

```text
2021-01-01 → 2026-07-31
```

Resultados:

```text
Metro:       24,456 claves fecha × linea
Metrobús:    14,266 claves fecha × linea

Registros totales:       38,722
Claves distintas:        38,722
Claves duplicadas:            0
Fechas distintas:         2,038
Afluencia NULL:                0
```

Script:

```text
proyecto/sql/quality/compatibilidad/01_compatibilidad_metro_metrobus.sql
```

Documento:

```text
proyecto/docs/checkpoint_compatibilidad_metro_metrobus.md
```

La granularidad anterior continúa siendo válida para esos dos sistemas, pero fue posteriormente generalizada al incorporar RTP.

---

### Iteración 3 — RTP

**Estado: VALIDADA.**

RTP completó:

```text
FUENTE OFICIAL
↓
RAW
↓
METADATA / PROCEDENCIA
↓
INSPECCIÓN
↓
SHA-256
↓
MANIFEST
↓
STAGING
↓
PERFILADO
↓
TYPED
↓
CLEAN
↓
VALIDACIÓN
↓
CONTRATO DE DATOS
↓
CHECKPOINT INDIVIDUAL
```

Resultados principales:

```text
Registros:                     41,676
Cobertura:        2022-01-01 → 2026-09-30
Fechas distintas:               1,734
Tipos de pago:                      3
Servicios CLEAN:                   21
```

Calidad:

```text
NaN / NULL:                       187
Ceros:                          7,450
Valores decimales:                 53
Grupos duplicados exactos:         81
Filas duplicadas exactas:         162
Grupos con colisión:              276
Filas con colisión:               552
Posibles outliers IQR:          4,688
```

Pérdida:

```text
STAGING → TYPED → CLEAN = 0
```

La fuente RTP utiliza:

```text
servicio
```

como dimensión operativa.

No existe evidencia suficiente para afirmar:

```text
servicio = linea
```

La combinación:

```text
fecha × servicio × tipo_pago
```

presenta colisiones y no constituye una clave natural única.

Las colisiones se preservan.

Pipeline de validación:

```text
proyecto/sql/quality/rtp/06_validacion_rtp.sql
```

Contrato:

```text
proyecto/docs/contrato_datos_rtp.md
```

Checkpoint individual:

```text
proyecto/docs/checkpoint_rtp.md
```

---

### Checkpoint RTP ↔ contrato multisistema

**Estado: APROBADO CON RESTRICCIONES.**

La incorporación de RTP demostró que:

```text
fecha × sistema × linea
```

no es suficientemente general para representar todos los sistemas.

El contrato multisistema preliminar fue actualizado a:

```text
fecha × sistema × unidad_operativa
```

Mapeo actualmente validado:

```text
Metro
→ unidad_operativa = linea

Metrobús
→ unidad_operativa = linea

RTP
→ unidad_operativa = servicio
```

`unidad_operativa` es una abstracción analítica.

No implica que:

```text
linea = servicio
```

semánticamente.

La ventana estrictamente común para los tres sistemas es:

```text
2022-01-01 → 2026-07-31
```

con:

```text
1,673 fechas distintas
```

Resultados del candidato multisistema:

```text
Metro:
20,076 registros
20,076 claves distintas
12 unidades operativas
0 claves con restricción

Metrobús:
11,711 registros
11,711 claves distintas
7 unidades operativas
0 claves con restricción

RTP:
13,382 registros
13,382 claves distintas
21 unidades operativas
223 claves con restricción
```

Resultado global:

```text
Registros totales:        45,169
Claves distintas:         45,169
Claves duplicadas:             0
Fechas distintas:          1,673
Afluencias NULL:             223
Claves con restricción:      223
```

Las restricciones RTP son:

```text
13,159 → OK
92     → COLISION
131    → AFLUENCIA_INCOMPLETA
```

Para las 223 claves problemáticas:

```text
afluencia = NULL
```

en la representación conceptual agregada.

No se calculan totales parciales ni se resuelven colisiones arbitrariamente.

Script:

```text
proyecto/sql/quality/compatibilidad/02_compatibilidad_rtp_contrato_preliminar.sql
```

Documento:

```text
proyecto/docs/checkpoint_compatibilidad_rtp_multisistema.md
```

---

### Iteración 4 — Cablebús

**Estado: VALIDADA.**

Cablebús completó el pipeline individual:

```text
FUENTE OFICIAL
↓
RAW
↓
METADATA / PROCEDENCIA
↓
INSPECCIÓN
↓
SHA-256
↓
MANIFEST
↓
STAGING
↓
PERFILADO
↓
TYPED
↓
CLEAN
↓
VALIDACIÓN
↓
CONTRATO DE DATOS
↓
CHECKPOINT INDIVIDUAL
```

Resultados principales:

```text
Registros:                      7,972
Cobertura:         2022-01-01 → 2026-09-30
Fechas distintas:                1,734
Tipos de pago:                       2
Líneas lógicas CLEAN:                3
```

Calidad:

```text
NULL / NaN:                         0
Ceros:                            207
Valores negativos:                  0
Valores decimales:                  0
Duplicados exactos:                 0
Colisiones:                         0
Posibles outliers IQR:              0
```

Conciliación entre capas:

```text
STAGING: 7,972
TYPED:   7,972
CLEAN:   7,972
```

Pérdida:

```text
STAGING → TYPED → CLEAN = 0
```

La granularidad individual validada es:

```text
fecha × linea × tipo_pago
```

Cada combinación:

```text
fecha × linea
```

contiene exactamente:

```text
2 filas
2 tipos de pago
```

Los tipos de pago observados son:

```text
Gratuidad
Prepago
```

Se identificaron cinco representaciones originales de `linea`:

```text
Línea 1
Línea 2
Linea 1
Linea 2
Linea 3
```

La evidencia temporal demostró una transición de representación a partir del 1 de mayo de 2025.

La homologación aprobada en CLEAN fue:

```text
Línea 1 → Linea 1
Línea 2 → Linea 2
```

Las representaciones que ya estaban normalizadas permanecieron sin modificación:

```text
Linea 1 → Linea 1
Linea 2 → Linea 2
Linea 3 → Linea 3
```

Antes de realizar la homologación se comprobó que no generaría colisiones en:

```text
fecha × linea × tipo_pago
```

Resultado:

```text
Claves con colisión:       0
Filas involucradas:        0
Registros excedentes:      0
```

CLEAN conserva:

```text
linea_original
```

para mantener trazabilidad respecto a la representación publicada por la fuente.

Filas cuya representación fue homologada:

```text
4,864
```

Dominio lógico CLEAN:

```text
Linea 1: 3,468 registros
Linea 2: 3,468 registros
Linea 3: 1,036 registros
```

El pipeline individual terminó con:

```text
7,972 registros
0 NULL de afluencia
207 ceros preservados
0 duplicados exactos
0 colisiones
0 outliers IQR globales
3 líneas lógicas
2 tipos de pago
```

Pipeline de validación:

```text
proyecto/sql/quality/cablebus/06_validacion_cablebus.sql
```

Contrato:

```text
proyecto/docs/contrato_datos_cablebus.md
```

Checkpoint individual:

```text
proyecto/docs/checkpoint_cablebus.md
```

Estado formal:

```text
PIPELINE INDIVIDUAL CABLEBÚS: VALIDADO
```

```text
CHECKPOINT INDIVIDUAL CABLEBÚS: APROBADO
```

---

### Checkpoint Cablebús ↔ contrato multisistema preliminar

**Compatibilidad Cablebús: APROBADA.**

**Estado global del contrato multisistema: APROBADO CON RESTRICCIONES.**

Cablebús fue evaluado contra el contrato multisistema preliminar:

```text
fecha × sistema × unidad_operativa
```

El mapeo validado para Cablebús es:

```text
sistema = Cablebús
unidad_operativa = linea
```

Su granularidad individual:

```text
fecha × linea × tipo_pago
```

puede agregarse de forma segura a:

```text
fecha × linea
```

mediante la suma de las dos categorías de `tipo_pago`, ya que todas las claves dentro de la ventana común contienen exactamente:

```text
2 filas
2 tipos de pago
0 NULL
0 colisiones
```

La ventana temporal estrictamente común entre:

```text
Metro
Metrobús
RTP
Cablebús
```

permanece en:

```text
2022-01-01 → 2026-07-31
```

con:

```text
1,673 fechas distintas
```

Cablebús dentro de esta ventana aporta:

```text
Registros detallados:          7,606
Claves fecha × linea:          3,803
Claves seguras:                3,803
Claves con restricción:            0
Unidades operativas:               3
Afluencias NULL:                   0
```

Cobertura por unidad operativa:

```text
Linea 1:
1,673 claves seguras
2022-01-01 → 2026-07-31

Linea 2:
1,673 claves seguras
2022-01-01 → 2026-07-31

Linea 3:
457 claves seguras
2025-05-01 → 2026-07-31
```

El candidato conceptual de cuatro sistemas produjo:

```text
Metro:       20,076 registros
Metrobús:    11,711 registros
RTP:         13,382 registros
Cablebús:     3,803 registros
```

Resultado global:

```text
Registros totales:        48,972
Claves distintas:         48,972
Claves duplicadas:             0
Fechas distintas:          1,673
Afluencias NULL:             223
Claves con restricción:      223
```

Las 223 restricciones pertenecen exclusivamente a RTP:

```text
92  → COLISION
131 → AFLUENCIA_INCOMPLETA
```

Cablebús aporta:

```text
3,803 claves
3,803 OK
0 restricciones
```

Por tanto, Cablebús no introduce nuevas restricciones ni obliga a modificar nuevamente la abstracción multisistema.

La clave conceptual continúa siendo:

```text
fecha × sistema × unidad_operativa
```

y la identidad mínima de una unidad continúa siendo:

```text
sistema × unidad_operativa
```

Esto es necesario porque, por ejemplo:

```text
Metro / Linea 1
≠
Cablebús / Linea 1
```

aunque ambas unidades compartan la misma etiqueta textual.

Script reproducible:

```text
proyecto/sql/quality/compatibilidad/03_compatibilidad_cablebus_contrato_preliminar.sql
```

Documento:

```text
proyecto/docs/checkpoint_compatibilidad_cablebus_multisistema.md
```

Resultado formal:

```text
COMPATIBILIDAD CABLEBÚS
↔
CONTRATO MULTISISTEMA PRELIMINAR

APROBADA
```

El contrato multisistema global permanece:

```text
APROBADO CON RESTRICCIONES
```

debido exclusivamente a las restricciones previamente documentadas de RTP.

---

### Contrato multisistema preliminar vigente

**Estado global: APROBADO CON RESTRICCIONES.**

Después de incorporar y evaluar formalmente Trolebús, el contrato analítico multisistema vigente continúa siendo:

```text
fecha × sistema × unidad_operativa
```

La dimensión:

```text
sistema
```

es obligatoria para preservar la semántica de cada red de transporte.

La identidad mínima de una unidad operativa es:

```text
sistema × unidad_operativa
```

No debe utilizarse `unidad_operativa` de manera aislada como identificador global.

Por ejemplo:

```text
Metro / Linea 1
≠
Cablebús / Linea 1
≠
Trolebús / Linea 1
```

aunque las tres unidades compartan una etiqueta textual similar.

---

#### Mapeo validado por sistema

Actualmente existe evidencia para:

```text
Metro
→ unidad_operativa = linea

Metrobús
→ unidad_operativa = linea

RTP
→ unidad_operativa = servicio

Cablebús
→ unidad_operativa = linea

Trolebús
→ unidad_operativa = linea
```

`unidad_operativa` continúa siendo una abstracción analítica común.

No implica que:

```text
linea de Metro
=
linea de Metrobús
=
servicio de RTP
=
linea de Cablebús
=
linea de Trolebús
```

sean conceptos operacionalmente idénticos.

La interpretación de cada unidad siempre debe realizarse dentro de su sistema correspondiente.

---

#### Ventana temporal común vigente

La ventana estrictamente común validada para:

```text
Metro
Metrobús
RTP
Cablebús
Trolebús
```

es:

```text
2022-01-01 → 2026-07-31
```

con:

```text
1,673 fechas distintas
```

La incorporación de Trolebús no redujo la ventana temporal común previamente establecida.

---

#### Estado del candidato multisistema

Dentro de la ventana común:

```text
Metro:
20,076 registros
20,076 claves distintas
12 unidades operativas
0 claves con restricción

Metrobús:
11,711 registros
11,711 claves distintas
7 unidades operativas
0 claves con restricción

RTP:
13,382 registros
13,382 claves distintas
21 unidades operativas
223 claves con restricción

Cablebús:
3,803 registros
3,803 claves distintas
3 unidades operativas
0 claves con restricción

Trolebús:
20,199 registros
20,199 claves distintas
17 unidades operativas
0 claves con restricción
```

Resultado global:

```text
Registros totales:        69,171
Claves distintas:         69,171
Claves duplicadas:             0
Fechas distintas:          1,673
Afluencias NULL:             223
Claves con restricción:      223
```

Por tanto:

```text
69,171 registros
=
69,171 claves distintas
```

y:

```text
claves duplicadas = 0
```

La clave conceptual:

```text
fecha × sistema × unidad_operativa
```

continúa siendo única para los cinco sistemas actualmente evaluados.

---

#### Restricciones conocidas

Las:

```text
223
```

claves con restricción pertenecen exclusivamente a RTP.

Distribución:

```text
13,159 → OK
92     → COLISION
131    → AFLUENCIA_INCOMPLETA
```

Para las 223 claves problemáticas de RTP:

```text
afluencia = NULL
```

en la representación conceptual agregada.

No se calculan totales parciales.

No se imputan valores faltantes.

No se resuelven colisiones de forma arbitraria.

Cablebús aporta:

```text
3,803 OK
0 restricciones
```

Trolebús aporta:

```text
20,199 OK
0 restricciones
```

Por tanto, ni Cablebús ni Trolebús incrementan las restricciones globales existentes.

---

#### Trolebús dentro del contrato multisistema

La granularidad individual validada de Trolebús es:

```text
fecha × linea × tipo_pago
```

Dentro de la ventana común existen:

```text
60,597 registros detallados
20,199 claves fecha × linea
```

Cada clave contiene exactamente:

```text
3 filas
3 tipos de pago
0 NULL
0 colisiones
```

Los tipos de pago son:

```text
Boleto
Gratuidad
Prepago
```

La agregación candidata:

```text
SUM(afluencia)
GROUP BY fecha, linea
```

produce:

```text
20,199 registros
20,199 claves distintas
0 claves duplicadas
0 restricciones
```

El mapeo aprobado es:

```text
sistema = Trolebús
unidad_operativa = linea
```

Resultado:

```text
COMPATIBILIDAD TROLEBÚS
↔
CONTRATO MULTISISTEMA

APROBADA
```

Script reproducible:

```text
proyecto/sql/quality/compatibilidad/04_compatibilidad_trolebus_contrato_preliminar.sql
```

Documento:

```text
proyecto/docs/checkpoint_compatibilidad_trolebus_multisistema.md
```

---

#### Medida común

La medida conceptual común continúa siendo:

```text
afluencia reportada
```

Cada sistema conserva su granularidad y semántica nativas antes de cualquier agregación.

Trolebús utiliza individualmente:

```text
NUMERIC(19,13)
```

y contiene valores decimales válidos.

Por tanto, una futura integración multisistema debe admitir:

```text
NUMERIC
```

como tipo de la medida común.

La promoción:

```text
INTEGER → NUMERIC
BIGINT  → NUMERIC
NUMERIC → NUMERIC
```

permite conservar la información de los diferentes sistemas sin pérdida de precisión.

No debe imponerse `BIGINT` como tipo común porque Trolebús contiene valores con componente decimal.

---

#### Reglas vigentes

- `sistema` es obligatorio;
- `unidad_operativa` debe interpretarse dentro de su sistema;
- la identidad global mínima es `sistema × unidad_operativa`;
- `NULL ≠ 0`;
- los ceros son valores válidos y se conservan;
- los valores decimales se conservan;
- los outliers se conservan;
- las colisiones no se resuelven sin evidencia;
- no se calculan totales parciales cuando falta algún componente requerido;
- las granularidades nativas permanecen preservadas;
- `estacion` permanece específica de Metro;
- `tipo_pago` permanece como detalle adicional de los sistemas que lo contienen;
- las banderas de calidad conservan trazabilidad con el sistema de origen;
- la medida multisistema futura debe admitir `NUMERIC`.

---

#### Estado de integración física

Todavía **NO existe**:

```text
integración física multisistema definitiva
tabla de hechos definitiva
modelo dimensional definitivo
dataset multisistema definitivo en processed/
cubo OLAP definitivo
```

Los resultados actuales constituyen un:

```text
contrato analítico multisistema validado
```

para seis sistemas.

La integración física continúa pendiente hasta cerrar el checkpoint multisistema final.

---

#### Sistemas actualmente incorporados al contrato

```text
Metro        → VALIDADO
Metrobús     → VALIDADO
RTP          → VALIDADO CON RESTRICCIONES EN EL CANDIDATO
Cablebús     → VALIDADO
Trolebús     → VALIDADO
Tren Ligero  → VALIDADO CON RESTRICCIÓN SEMÁNTICA
```

Compatibilidad:

```text
Metro ↔ Metrobús
→ APROBADO CON RESTRICCIONES

RTP ↔ contrato multisistema
→ APROBADO CON RESTRICCIONES

Cablebús ↔ contrato multisistema
→ APROBADO

Trolebús ↔ contrato multisistema
→ APROBADO

Tren Ligero ↔ contrato multisistema
→ APROBADO CON RESTRICCIONES
```

Contrato vigente:

```text
fecha × sistema × unidad_operativa
```

Mapeo:

```text
Metro
→ unidad_operativa = linea
→ origen = FUENTE

Metrobús
→ unidad_operativa = linea
→ origen = FUENTE

RTP
→ unidad_operativa = servicio
→ origen = FUENTE

Cablebús
→ unidad_operativa = linea
→ origen = FUENTE

Trolebús
→ unidad_operativa = linea
→ origen = FUENTE

Tren Ligero
→ unidad_operativa = Sistema completo
→ origen = DERIVADA PARA INTEGRACIÓN
```

Estado global:

```text
APROBADO CON RESTRICCIONES
```

Candidato actual:

```text
70,844 registros
70,844 claves distintas
0 claves duplicadas
1,673 fechas distintas
223 claves con restricción de calidad
```

Las 223 restricciones de calidad pertenecen exclusivamente a RTP.

Tren Ligero no agrega restricciones de calidad; su restricción es semántica debido a que:

```text
unidad_operativa = Sistema completo
```

es una dimensión derivada exclusivamente para integración.

---

### Siguiente bloque técnico

### Iteración 6 — Tren Ligero

**Estado: VALIDADA.**

Tren Ligero completó:

```text
FUENTE OFICIAL
↓
RAW
↓
METADATA / PROCEDENCIA
↓
INSPECCIÓN
↓
SHA-256
↓
MANIFEST
↓
STAGING
↓
PERFILADO
↓
TYPED
↓
CLEAN
↓
VALIDACIÓN
↓
CONTRATO DE DATOS
↓
CHECKPOINT INDIVIDUAL
↓
COMPATIBILIDAD MULTISISTEMA
```

Resultados principales:

```text
Registros STAGING: 3,530
Registros TYPED:   3,530
Registros CLEAN:   3,530
Pérdida:               0
```

Cobertura individual:

```text
2022-01-01 → 2026-10-31
1,765 fechas distintas
```

Granularidad individual:

```text
fecha × tipo_pago
```

Dominio:

```text
Gratuidad
Prepago
```

Calidad:

```text
NULL de afluencia:            0
Ceros:                        0
Valores decimales:          516
Negativos:                    0
Duplicados exactos:           0
Colisiones:                   0
Posibles outliers IQR:        0
```

La medida `afluencia` utiliza:

```text
NUMERIC(18,12)
```

La fuente no contiene:

```text
linea
servicio
unidad_operativa
```

y el pipeline individual no creó artificialmente dichas dimensiones.

Estado formal:

```text
PIPELINE INDIVIDUAL TREN LIGERO: VALIDADO
CHECKPOINT INDIVIDUAL TREN LIGERO: APROBADO
```

### Checkpoint Tren Ligero ↔ contrato multisistema

**Estado: APROBADO CON RESTRICCIONES.**

La ventana común de los seis sistemas permanece:

```text
2022-01-01 → 2026-07-31
```

con:

```text
1,673 fechas distintas
```

Dentro de dicha ventana, Tren Ligero aporta:

```text
1,673 claves
1,673 claves estructuralmente OK
0 NULL
0 duplicadas
0 restricciones de calidad
```

Para incorporarlo conceptualmente al contrato se validó:

```text
sistema = Tren Ligero
unidad_operativa = Sistema completo
```

La dimensión:

```text
Sistema completo
```

es **DERIVADA PARA INTEGRACIÓN** y no constituye una columna física de la fuente.

La agregación diaria:

```text
SUM(afluencia)
GROUP BY fecha
```

preserva exactamente la demanda:

```text
Afluencia origen:     128,678,219.683676
Afluencia candidato:  128,678,219.683676
Diferencia:                           0
```

El candidato multisistema de seis sistemas produce:

```text
Metro:          20,076
Metrobús:       11,711
RTP:            13,382
Cablebús:        3,803
Trolebús:       20,199
Tren Ligero:     1,673
----------------------
Total:          70,844
```

Validación global:

```text
Registros totales:       70,844
Claves distintas:        70,844
Claves duplicadas:            0
Fechas distintas:         1,673
Afluencias NULL:            223
Claves con restricción:     223
```

Las 223 restricciones de calidad continúan perteneciendo exclusivamente a RTP.

Resultado Tren Ligero:

```text
COMPATIBILIDAD TREN LIGERO
↔
CONTRATO MULTISISTEMA

APROBADA CON RESTRICCIONES
```

---

### Contrato multisistema vigente

El contrato conceptual vigente continúa siendo:

```text
fecha × sistema × unidad_operativa
```

Mapeo validado para los seis sistemas:

```text
Metro
→ unidad_operativa = linea
→ origen = FUENTE

Metrobús
→ unidad_operativa = linea
→ origen = FUENTE

RTP
→ unidad_operativa = servicio
→ origen = FUENTE

Cablebús
→ unidad_operativa = linea
→ origen = FUENTE

Trolebús
→ unidad_operativa = linea
→ origen = FUENTE

Tren Ligero
→ unidad_operativa = Sistema completo
→ origen = DERIVADA PARA INTEGRACIÓN
```

Ventana estrictamente común:

```text
2022-01-01 → 2026-07-31
```

Resultado:

```text
70,844 registros
70,844 claves distintas
0 claves duplicadas
1,673 fechas distintas
223 claves con restricción de calidad
```

Estado global:

```text
APROBADO CON RESTRICCIONES
```

La futura medida multisistema debe admitir:

```text
NUMERIC
```

para preservar sin pérdida los valores enteros y decimales de todos los sistemas.

La integración física continúa pendiente.

---

### Siguiente bloque técnico

Ya no existen sistemas individuales pendientes dentro del alcance actualmente definido.

El siguiente paso es:

```text
CHECKPOINT MULTISISTEMA FINAL
```

El orden de trabajo pasa a ser:

```text
Seis pipelines individuales validados
↓
Seis sistemas evaluados contra el contrato
↓
CHECKPOINT MULTISISTEMA FINAL
↓
INTEGRACIÓN FÍSICA MULTISISTEMA
↓
MODELO DIMENSIONAL
↓
OLAP
↓
EDA CONSOLIDADO
↓
MINERÍA DE DATOS
↓
EVALUACIÓN
```

Todavía no debe construirse la integración física antes de cerrar formalmente el checkpoint multisistema final.

---

### Documentación vigente del proyecto

Documentación general:

- `proyecto/README.md`

Metro:

- `proyecto/docs/contrato_datos_metro.md`
- `proyecto/docs/metro_fuentes_y_calidad.md`

Metrobús:

- `proyecto/docs/contrato_datos_metrobus.md`
- `proyecto/docs/checkpoint_metrobus.md`

Compatibilidad Metro ↔ Metrobús:

- `proyecto/docs/checkpoint_compatibilidad_metro_metrobus.md`

RTP:

- `proyecto/docs/contrato_datos_rtp.md`
- `proyecto/docs/checkpoint_rtp.md`

Compatibilidad RTP ↔ contrato multisistema:

- `proyecto/docs/checkpoint_compatibilidad_rtp_multisistema.md`

Cablebús:

- `proyecto/docs/contrato_datos_cablebus.md`
- `proyecto/docs/checkpoint_cablebus.md`

Compatibilidad Cablebús ↔ contrato multisistema:

- `proyecto/docs/checkpoint_compatibilidad_cablebus_multisistema.md`

**Regla:** `practicaXX/` conserva entregables históricos; `proyecto/` contiene únicamente el producto semestral acumulativo y vigente.

---

# 1. Contexto académico

| Elemento | Información |
|---|---|
| Institución | Instituto Politécnico Nacional |
| Unidad académica | Escuela Superior de Cómputo (ESCOM) |
| Programa académico | Licenciatura en Ciencia de Datos |
| Unidad de aprendizaje | Minería de Datos |
| Semestre curricular | V |
| Periodo del proyecto | 2026-B |
| Equipo | Equipo 13 |
| Repositorio | `mineria-datos-equipo13` |
| Visibilidad | Público |
| Rama estable | `main` |

La Unidad de Aprendizaje busca implementar procesos de minería de datos utilizando modelos de datos, procesamiento analítico en línea y técnicas de minado. El proyecto semestral debe evolucionar desde la comprensión y preparación de los datos hasta la construcción, evaluación e interpretación de modelos.

---

# 2. Equipo y responsabilidades

| Integrante | Rol principal | Rol complementario | Responsabilidades base |
|---|---|---|---|
| **Navarrete Flores Yariel** | Coordinador | Analista de datos | Control de alcance, coordinación, CRISP-DM, análisis, integración de entregables, revisión de Pull Requests y seguimiento del repositorio |
| **Nava Villar Eric** | Ingeniero de datos | Arquitecto | Ingesta, PostgreSQL, estructura de datos, auditoría, ETL, RAW/CLEAN, integración y arquitectura |
| **Uribe Sánchez Edén** | Machine Learning | Visualizador | EDA, Tableau, preparación para modelado, modelos, evaluación, interpretación y comunicación visual |

### 2.1 Principio de corresponsabilidad

Los roles indican una **responsabilidad primaria**, no propiedad exclusiva.

Ejemplo:

- Eric puede ser responsable principal de un ETL, pero otro integrante debe poder entenderlo y revisarlo.
- Edén puede desarrollar una visualización o modelo, pero debe quedar documentado y reproducible.
- Yariel coordina e integra, pero también debe trabajar mediante ramas y Pull Requests.

Ninguna parte crítica del proyecto debe depender únicamente del conocimiento de una persona.

---

# 3. Nombre del proyecto semestral

## **Inteligencia de demanda de los principales sistemas de transporte público de la Ciudad de México**

---

# 4. Planteamiento del problema

Los datos de afluencia de los principales sistemas de transporte público de la Ciudad de México se publican de forma separada y pueden presentar diferencias en:

- periodos históricos;
- nombres de variables;
- granularidad;
- estructuras de archivo;
- codificación;
- categorías;
- unidades operativas;
- cobertura temporal;
- nivel de detalle.

Esta heterogeneidad dificulta construir una visión integrada y comparable de la demanda.

Antes de aplicar técnicas de minería de datos se requiere un proceso reproducible que permita:

1. localizar y documentar las fuentes;
2. preservar los datos originales;
3. cargar los datos a un DBMS;
4. perfilar su estructura;
5. auditar calidad;
6. limpiar y homologar;
7. integrar sistemas compatibles;
8. definir una granularidad analítica;
9. construir una base histórica;
10. habilitar análisis OLAP;
11. preparar variables para minería;
12. modelar;
13. evaluar;
14. interpretar;
15. comunicar los resultados.

---

# 5. Pregunta de minería

> **¿Qué patrones temporales y operativos caracterizan la demanda de los principales sistemas de transporte público de la Ciudad de México y en qué medida dichos patrones pueden utilizarse para clasificar o estimar niveles de afluencia?**

---

# 6. Hipótesis de trabajo

La demanda presenta patrones diferenciables por variables como:

- sistema de transporte;
- línea;
- estación o unidad operativa equivalente;
- día;
- mes;
- periodo del año;
- modalidad de acceso, cuando esté disponible.

Estos patrones pueden permitir identificar perfiles de comportamiento y, posteriormente, construir modelos capaces de **clasificar o estimar niveles de afluencia** a partir de información histórica.

La hipótesis deberá ser revisada conforme aumente la cobertura multisistema y se defina con precisión la variable objetivo del modelado.

---

# 7. Objetivo general

Analizar y modelar los patrones históricos de demanda de los principales sistemas de transporte público de la Ciudad de México mediante técnicas de minería de datos, integrando información oficial de afluencia para identificar comportamientos temporales y operativos y evaluar modelos descriptivos y predictivos.

---

# 8. Objetivos específicos

1. Recolectar y documentar conjuntos oficiales de afluencia de los sistemas seleccionados.
2. Preservar los datos originales en una capa RAW.
3. Diseñar un proceso ETL reproducible.
4. Perfilar los conjuntos de datos antes de modificarlos.
5. Detectar y documentar problemas de calidad.
6. Limpiar, homologar e integrar las fuentes sin destruir trazabilidad.
7. Construir una base histórica analítica.
8. Definir un modelo multidimensional para análisis OLAP.
9. Analizar estadísticamente evolución, distribución, variabilidad y atipicidad.
10. Preparar variables para técnicas descriptivas y predictivas.
11. Aplicar técnicas de minería coherentes con la pregunta del proyecto.
12. Evaluar modelos con métricas apropiadas.
13. Analizar interpretabilidad y limitaciones.
14. Comunicar hallazgos mediante visualización, reporte, presentación y exposición.
15. Mantener el proyecto reproducible y versionado mediante Git y GitHub.

---

# 9. Alcance actual

## 9.1 Sistemas contemplados

El proyecto se desarrolla de forma incremental.

### Iteraciones individuales validadas

- **STC Metro**
- **Metrobús**
- **RTP**
- **Cablebús**
- **Trolebús**
- **Tren Ligero**

Los seis sistemas seleccionados han completado su pipeline individual de preparación y validación.

La incorporación de una fuente no se realizó únicamente porque existiera. Para cada sistema se comprobó:

- procedencia;
- cobertura;
- esquema;
- granularidad;
- calidad;
- compatibilidad temporal;
- compatibilidad semántica;
- utilidad para la pregunta de minería.

El siguiente paso ya no consiste en incorporar otro sistema individual, sino en cerrar formalmente el **checkpoint multisistema final** antes de construir la integración física.

## 9.2 Fuera de alcance actual

Salvo que el profesor indique un cambio, no se considera parte del alcance inicial:

- ruteo en tiempo real;
- optimización operacional de rutas;
- predicción de retrasos;
- causalidad de cambios de demanda;
- recomendaciones personalizadas de viaje;
- sistemas de navegación;
- inferencias causales sin diseño estadístico que las sustente.

El proyecto puede describir asociaciones o cambios observados, pero **no debe convertir correlación en causalidad**.

---

# 10. Metodología principal: CRISP-DM

El proyecto se organiza principalmente mediante **CRISP-DM**.

| Fase | Propósito | Estado actual |
|---|---|---|
| 1. Comprensión del negocio/problema | Problema, pregunta, hipótesis, objetivos, alcance y criterios de éxito | **Avanzada** |
| 2. Comprensión de los datos | Fuentes, volumen, cobertura, granularidad, diccionarios, perfilado y calidad | **Seis sistemas caracterizados** |
| 3. Preparación de los datos | Ingesta, limpieza, homologación, integración, transformación y variables derivadas | **Histórica y estrella validadas** |
| 4. Modelado | Técnicas estadísticas, asociación, árboles, redes y modelos pertinentes | **K-means y árbol documentados** |
| 5. Evaluación | Métricas, validación, comparación, interpretación y limitaciones | **Validación 2025 y prueba retrospectiva 2026** |
| 6. Despliegue académico | Base analítica, tablero, reporte, presentación, código y exposición | **Documentación publicada. MP4 pendiente** |

CRISP-DM es iterativo. Una fase posterior puede obligar a regresar a una fase anterior.

---

# 11. Fases operativas del proyecto

Para trabajar con mayor detalle, el equipo utiliza la siguiente ruta operativa:

| Fase operativa | Resultado esperado |
|---|---|
| 0. Fundamentos | Reglas, herramientas, repositorio y metodología |
| 1. Formulación | Problema, pregunta, hipótesis, objetivos y alcance |
| 2. Datos | Inventario, fuentes, diccionarios, granularidad y auditoría inicial |
| 3. ETL | RAW → staging → tipado → limpieza → consolidación |
| 4. Data Warehouse / OLAP | Modelo dimensional y consultas analíticas |
| 5. EDA | Análisis descriptivo, temporal, operativo y visual |
| 6. Minería | Construcción de modelos y patrones |
| 7. Evaluación | Validación, métricas, comparación e interpretación |
| 8. Interpretación | Hallazgos, limitaciones y conocimiento obtenido |
| 9. Entregables | Reporte, presentación, código, datos y exposición |

---

# 12. Arquitectura de datos objetivo

La arquitectura debe conservar trazabilidad desde la fuente hasta el resultado final.

```text
FUENTES OFICIALES
      │
      ▼
RAW
(datos originales, inmutables)
      │
      ▼
STAGING
(carga inicial / tipos flexibles)
      │
      ▼
PERFILADO Y AUDITORÍA
(nulos, duplicados, dominios, claves, formatos, outliers)
      │
      ▼
TIPADO
(conversión controlada a tipos correctos)
      │
      ▼
CLEAN
(correcciones y homologación)
      │
      ▼
CONSOLIDACIÓN / INTEGRACIÓN
(unión de fuentes compatibles)
      │
      ▼
PROCESSED / ANALYTICAL
(datos preparados para análisis)
      │
      ├─────────────► OLAP
      │
      ├─────────────► EDA / TABLEAU
      │
      └─────────────► FEATURES / MODELOS
                            │
                            ▼
                       EVALUACIÓN
                            │
                            ▼
                       RESULTADOS
```

---

# 13. Capas de datos

## 13.1 RAW

Contiene los archivos exactamente como fueron obtenidos.

Reglas:

- No corregir.
- No renombrar columnas dentro del archivo original.
- No eliminar filas.
- No sobreescribir una descarga anterior sin documentarlo.
- Registrar fuente y fecha de obtención.
- Los archivos grandes RAW **no se versionan en Git**.

## 13.2 STAGING

Zona de ingestión inicial al DBMS.

Objetivos:

- cargar sin perder información;
- detectar problemas antes de tipar;
- evitar transformaciones prematuras;
- permitir auditoría reproducible.

## 13.3 TYPED / tipada

Convierte campos desde staging a tipos controlados:

- fechas;
- enteros;
- numéricos;
- booleanos;
- categorías.

Toda conversión debe contemplar qué sucede cuando un valor no puede convertirse.

## 13.4 CLEAN

Capa donde se aplican correcciones justificadas:

- codificación;
- homologación;
- formatos;
- variables derivadas;
- banderas de calidad.

Una transformación CLEAN debe poder explicarse mediante:

> problema → evidencia → decisión → transformación → validación.

## 13.5 PROCESSED / ANALYTICAL

Datos específicamente preparados para:

- agregaciones;
- OLAP;
- EDA;
- minería;
- modelado;
- evaluación.

No debe confundirse con RAW ni con CLEAN.

---

# 14. Política de calidad de datos

## 14.1 Principio general

> **Detectar una anomalía no significa que deba eliminarse.**

Toda decisión debe sustentarse en evidencia.

## 14.2 Aspectos mínimos de auditoría

Cada nueva fuente debe revisar al menos:

- número de filas;
- número de columnas;
- nombres de variables;
- tipos;
- cobertura temporal;
- granularidad;
- nulos;
- duplicados exactos;
- colisiones de claves candidatas;
- valores negativos cuando no sean válidos;
- categorías;
- codificación;
- fechas;
- dominios;
- valores extremos;
- consistencia entre columnas;
- consistencia con diccionario oficial.

## 14.3 Nulos

Antes de imputar o eliminar:

1. cuantificar;
2. localizar;
3. determinar si el nulo es estructural o anómalo;
4. documentar;
5. justificar el tratamiento.

## 14.4 Duplicados

Distinguir:

- duplicado exacto;
- repetición válida;
- colisión de una clave candidata;
- múltiples registros válidos a mayor granularidad.

No eliminar registros solo porque una combinación aparente repetirse.

## 14.5 Outliers

Un outlier estadístico no implica un error de captura.

Opciones posibles:

- conservar;
- marcar;
- investigar;
- filtrar solo en análisis específicos;
- transformar únicamente con justificación.

## 14.6 Ceros

Un valor cero puede representar un estado real.

No convertir automáticamente cero a nulo ni eliminarlo.

## 14.7 Codificación

Problemas como mojibake deben resolverse preservando:

- valor original;
- regla de corrección;
- valor homologado;
- evidencia de que la corrección no altera categorías legítimas.

---

# 15. Baseline técnico: Práctica 1

La Práctica 1 constituye la primera iteración técnica documentada del proyecto.

## 15.1 Recursos analizados

### Metro Simple

| Propiedad | Valor |
|---|---|
| Registros | 1,180,920 |
| Cobertura | 2010-01-01 a 2026-07-31 |
| Granularidad | fecha – línea – estación |
| Formato | CSV |

### Metro Desglosada

| Propiedad | Valor |
|---|---|
| Registros | 1,192,230 |
| Cobertura | 2021-01-01 a 2026-07-31 |
| Granularidad | fecha – línea – estación – tipo_pago |
| Formato | CSV |

## 15.2 Hallazgos principales

En el recurso simple se documentaron, entre otros:

- 0 nulos en los campos auditados;
- 0 duplicados exactos;
- 31 grupos de colisión de clave candidata;
- 62 filas involucradas en esas colisiones;
- 62,025 registros con afluencia igual a cero;
- 66,361 observaciones detectadas como outliers por IQR;
- problemas de mojibake en nombres de estaciones;
- variantes de codificación en líneas.

En el recurso desglosado también se documentaron ceros, outliers y problemas de representación, sin tratarlos automáticamente como errores.

## 15.3 Decisiones establecidas

- RAW se preserva.
- CLEAN no elimina filas sin justificación.
- Ceros se conservan y pueden marcarse.
- Outliers se conservan y pueden marcarse.
- Colisiones de clave se conservan mientras no exista evidencia suficiente para resolverlas.
- Se derivan variables temporales cuando sean útiles.
- Las visualizaciones analíticas pueden aplicar filtros documentados sin destruir los datos base.

## 15.4 Flujo validado

```text
Portal de Datos Abiertos CDMX
        ↓
RAW
        ↓
PostgreSQL
        ↓
Auditoría SQL
        ↓
CLEAN
        ↓
Tableau
        ↓
Preparación para OLAP / minería
```

La Práctica 1 se conserva en el repositorio como histórico y está marcada con el tag:

```text
practica-01-entregada
```

---

# 16. Práctica 2 — Estado operativo

> **Estado: ENTREGADA Y VALIDADA**

La Práctica 2 se desarrolló con trazabilidad en Git/GitHub y se encuentra entregada y validada.

Su estructura actual es:

```text
practica02/
│
├── README.md
│
├── data/
│   ├── raw/
│   ├── catalogos/
│   ├── manifest_fuentes.csv
│   └── README.md
│
├── sql/
│   ├── README.md
│   └── postgresql/
│       ├── 00_database.sql
│       ├── 01_stage.sql
│       ├── 02_ingesta.sql
│       ├── 03_perfilado.sql
│       ├── 04_tabla_tipada.sql
│       ├── 05_consolidacion.sql
│       ├── 06_calidad.sql
│       ├── 07_eda.sql
│       └── 08_validacion_final.sql
│
├──scripts/
│    ├── inspeccionar_fuentes.py
│    ├── preparar_2022.py
│    └── perfilar_fuentes.py
│
│
├── docs/
│   ├── inspeccion_inicial.md
│   ├── problemas_calidad.md
│   ├── decisiones_limpieza.md
│   └── bitacora.md
│
├── evidencias/
│    ├── Reporte_Practica_2_Equipo13.docx
│    ├── Reporte_Practica_2_Equipo13.pdf
│    └── README.md
│
└── reporte/
    └── README.md
```

## 16.1 Orden lógico PostgreSQL

```text
00_database.sql
      ↓
01_stage.sql
      ↓
02_ingesta.sql
      ↓
03_perfilado.sql
      ↓
04_tabla_tipada.sql
      ↓
05_consolidacion.sql
      ↓
06_calidad.sql
      ↓
07_eda.sql
      ↓
08_validacion_final.sql
```

La numeración indica orden lógico de ejecución.

## 16.2 PostgreSQL y SQL Server

- **PostgreSQL** es la implementación principal del proyecto.
- **SQL Server** se utiliza como implementación secundaria/comparativa cuando la práctica lo requiera.
- No se mantendrá artificialmente paridad absoluta entre ambos motores si el curso no la exige.
- La arquitectura semestral principal continuará construyéndose alrededor de PostgreSQL.

---

# 17. Registro real de prácticas del curso

Esta tabla representa **lo que realmente asigna el profesor**, no lo que suponemos que ocurrirá.

Debe actualizarse cada vez que exista una nueva práctica.

| # | Práctica real asignada | Relación con proyecto semestral | Estado | Carpeta / evidencia |
|---|---|---|---|---|
| 1 | Definición del proyecto semestral | Directa | ✅ Entregada | [practica01/](practica01/) |
| 2 | Práctica 2 completada conforme a las instrucciones de la entrega | Relacionada con preparación, calidad, SQL y reproducibilidad| ✅ Entregada | [practica02/](practica02/) |
| 3 | Modelo multidimensional y ETL | Diseño dimensional, migración y exploración de registros de COVID-19 | ✅ Entregada | [practica03/](practica03/) |
| 4 | Lattice de cubos de datos y exploración OLAP | Exploración del modelo de vigilancia de la Práctica 3 mediante cubos y un tablero en Metabase | ✅ Entregada | [practica04/](practica04/) |
| 5 | Correlaciones y clasificación de hospitalización | Modelado en Spark sobre los cubos de vigilancia COVID-19 | Reporte y resultados publicados | [Práctica 5](practica05/) |
| 6 | Proyecto integrador final | Demanda del transporte público de la CDMX | Entrega documental publicada. MP4 pendiente | [Práctica 6](practica06/) |
| 7 | Por definir | Por determinar | ⚪ Pendiente | — |
| 8 | Por definir | Por determinar | ⚪ Pendiente | — |
| 9 | Por definir | Por determinar | ⚪ Pendiente | — |
| 10 | Por definir | Por determinar | ⚪ Pendiente | — |

> La cantidad real de prácticas y su relación con el proyecto dependerán de las instrucciones del profesor.

---

# 18. Referencia curricular de prácticas

El programa oficial de la Unidad de Aprendizaje incluye como referencia una secuencia de diez prácticas:

| Referencia | Nombre en programa oficial | Unidad |
|---|---|---|
| 1 | Creación de cubos de datos | I |
| 2 | Administración de un cubo de datos | I |
| 3 | Preprocesamiento de datos I | II |
| 4 | Preprocesamiento de datos II | II |
| 5 | Técnicas de modelado I | III |
| 6 | Técnicas de modelado II | III |
| 7 | Técnicas de modelado III | III |
| 8 | Técnicas de modelado IV | III |
| 9 | Obtención e interpretación de los modelos obtenidos | IV |
| 10 | Evaluación del modelo | IV |

**Importante:** esta tabla es una referencia curricular. No sustituye las instrucciones reales del profesor ni significa que las prácticas del grupo deban tener exactamente esos nombres, números o entregables.

---

# 19. Arquitectura técnica del proyecto

## 19.1 DBMS principal

### PostgreSQL + DBeaver

Uso previsto:

- carga RAW;
- staging;
- auditoría;
- consultas;
- tipado;
- CLEAN;
- integración;
- índices;
- trazabilidad;
- base histórica;
- modelo dimensional;
- consultas OLAP.

## 19.2 SQL Server

Uso previsto:

- ejercicios o comparaciones solicitadas;
- implementación secundaria en prácticas específicas;
- validación de portabilidad conceptual cuando corresponda.

No reemplaza a PostgreSQL como arquitectura principal salvo decisión documentada del equipo/profesor.

## 19.3 Python

### pandas

Uso previsto:

- automatización ETL;
- análisis estadístico;
- preparación de variables;
- validaciones;
- integración cuando sea conveniente;
- exportación reproducible.

### scikit-learn

Uso previsto:

- árboles de decisión;
- modelos complementarios;
- pipelines;
- evaluación;
- selección/preparación de variables.

### Redes neuronales

Se definirán cuando la fase de modelado lo requiera y exista una formulación adecuada del problema.

## 19.4 PySpark

Se utilizará **solo si el volumen o la práctica justifican procesamiento distribuido**.

No se incorporará únicamente por complejidad tecnológica.

## 19.5 Tableau

Uso previsto:

- EDA;
- verificación visual;
- tendencias;
- comparación;
- comunicación de resultados;
- apoyo a hallazgos.

Las visualizaciones deben construirse sobre capas analíticas controladas, no sobre archivos manipulados manualmente sin trazabilidad.

## 19.6 Git + GitHub

Uso previsto:

- control de versiones;
- colaboración;
- Issues;
- ramas;
- Pull Requests;
- revisión;
- tags;
- historial;
- trazabilidad técnica.

---

# 20. Modelo dimensional / OLAP

El Equipo 13 implementó y validó en PostgreSQL un esquema en estrella
para analizar la afluencia diaria de los seis sistemas de transporte.
La tabla `proyecto.hecho_afluencia_unidad_dia` contiene una fila por fecha
y unidad operativa. Cada unidad se identifica dentro de su sistema.

La estrella conserva los 168,053 hechos de la base histórica. La conciliación
por sistema confirmó cero claves faltantes, cero sobrantes y cero diferencias
de afluencia, calidad o procedencia. Las 70,844 observaciones de la ventana
común están incluidas en ese total.

Las consultas OLAP permiten comparar la afluencia diaria promedio por tipo
de día y analizar la variación mensual por línea de Metro o servicio de RTP.
Ambas informan cuántos días respaldan cada resultado.

- [Diseño de la estrella, controles y resultados](proyecto/docs/modelo_dimensional_multisistema.md)
- [Scripts de creación, carga, conciliación y consultas OLAP](proyecto/sql/olap/)

---

# 21. Plan de minería de datos

Las técnicas deben responder a la pregunta del proyecto y a los datos disponibles.

## 21.1 Estadística

Objetivos:

- describir demanda;
- variabilidad;
- tendencia;
- estacionalidad;
- comparación;
- distribución;
- atipicidad.

## 21.2 Reglas de asociación

Se evaluarán solo si existe una representación transaccional o categórica que haga razonable medir:

- soporte;
- confianza;
- lift.

No se forzarán reglas de asociación sobre datos que no tengan semántica apropiada.

## 21.3 Árboles de decisión

Posibles usos:

- clasificación de niveles de demanda;
- interpretación de reglas;
- identificación de variables relevantes.

## 21.4 Redes neuronales

Se utilizarán cuando:

- exista suficiente volumen;
- exista una variable objetivo bien definida;
- su complejidad esté justificada;
- pueda evaluarse correctamente;
- exista comparación con modelos más simples.

## 21.5 Modelos complementarios

Pueden incorporarse modelos adicionales si ayudan a construir una línea base o mejorar la comparación, siempre documentando por qué se utilizan.

---

# 22. Evaluación de modelos

La evaluación dependerá del tipo de problema final.

## Si es regresión

Métricas candidatas:

- MAE
- RMSE
- R²

## Si es clasificación

Métricas candidatas:

- accuracy;
- precision;
- recall;
- F1;
- matriz de confusión;
- ROC-AUC cuando corresponda.

## Si son reglas de asociación

- soporte;
- confianza;
- lift.

## Reglas de evaluación

- evitar fuga de información;
- separar datos de entrenamiento y evaluación;
- documentar estrategia de partición;
- preferir particiones temporales cuando la tarea sea predictiva sobre el futuro;
- comparar contra una línea base;
- registrar hiperparámetros;
- fijar semillas cuando aplique;
- no elegir un modelo únicamente por una métrica;
- interpretar errores y limitaciones.

---

# 23. Estructura oficial del repositorio

```text
mineria-datos-equipo13/
│
├── README.md
├── .gitignore
├── .gitattributes
│
├── practica01/
│   └── histórico completo de la entrega
│
├── practica02/
│   ├── README.md
│   ├── data/
│   ├── sql/
│   ├── docs/
│   ├── evidencias/
│   └── reporte/
│
├── practica03/
├── practica04/
├── practica05/
├── practica06/
└── proyecto/
    ├── README.md
    │
    ├── data/
    │   ├── raw/
    │   ├── clean/
    │   ├── processed/
    │   └── metadata/
    │
    ├── sql/
    │   ├── ingestion/
    │   ├── quality/
    │   ├── integration/
    │   └── olap/
    │
    ├── etl/
    ├── notebooks/
    ├── models/
    ├── tableau/
    └── docs/
```

---

# 24. Diferencia entre `practicaXX/` y `proyecto/`

Esta regla es fundamental.

## `practicaXX/`

Responde:

> **¿Qué se hizo y entregó específicamente en esta práctica?**

Puede contener:

- instrucciones;
- SQL;
- evidencias;
- documentos;
- capturas;
- reporte;
- resultados propios de esa práctica.

## `proyecto/`

Responde:

> **¿Cuál es el estado acumulativo, reusable y técnicamente vigente del proyecto semestral?**

Debe contener solo componentes que hayan sido:

- validados;
- generalizados;
- integrados;
- aceptados como parte del producto semestral.

### Promoción de componentes

Ejemplo:

```text
practica02/sql/postgresql/06_calidad.sql
                 │
                 │ validación
                 ▼
proyecto/sql/quality/...
```

La práctica desarrolla y demuestra.

El proyecto conserva y generaliza.

No se debe copiar todo automáticamente desde una práctica hacia `proyecto/`.

---

# 25. Política de archivos y datos en Git

## Se versiona

- código;
- SQL;
- Markdown;
- diccionarios pequeños;
- metadatos;
- manifiestos;
- configuraciones no secretas;
- notebooks;
- documentación;
- evidencias razonables;
- reportes;
- presentaciones;
- archivos de Tableau cuando su tamaño sea razonable.

## No se versiona normalmente

- datasets RAW grandes;
- respaldos de bases de datos;
- archivos temporales;
- entornos virtuales;
- credenciales;
- tokens;
- llaves;
- `.env`;
- archivos innecesarios generados por software.

## Regla de seguridad

Nunca subir:

- contraseñas;
- tokens GitHub;
- claves privadas;
- cadenas de conexión con credenciales;
- información personal sensible.

---

# 26. Manifiesto de fuentes

Cada práctica o componente que incorpore datos debe mantener un inventario.

Ejemplo de campos:

```text
archivo
organismo
fuente
url
fecha_descarga
periodo
filas
columnas
formato
checksum
observaciones
```

El checksum recomendado para verificar identidad de archivos es SHA-256.

La existencia de un archivo local no es suficiente para considerarlo reproducible: debe conocerse su procedencia.

---

# 27. Convenciones de SQL

Los scripts deben:

- tener propósito explícito;
- tener orden de ejecución;
- evitar pasos manuales no documentados;
- incluir validaciones;
- registrar conteos relevantes;
- no destruir RAW;
- documentar decisiones no evidentes;
- ser reproducibles desde un estado conocido.

En prácticas con secuencia de scripts se utilizará numeración:

```text
00_
01_
02_
03_
...
```

Los nombres deben describir la función del script.

---

# 28. Convenciones de Python

Cuando exista código Python:

- funciones antes que bloques repetidos;
- nombres descriptivos;
- rutas configurables;
- evitar rutas absolutas personales;
- registrar dependencias;
- usar `random_state` cuando corresponda;
- separar exploración de código reusable;
- evitar modificar RAW;
- documentar inputs y outputs.

Los notebooks son para exploración y comunicación.

La lógica reusable debe migrar gradualmente a módulos dentro de `proyecto/etl/` o componentes equivalentes.

---

# 29. Convención de evidencias

Evitar nombres como:

```text
Captura1.png
Captura2.png
final.png
final2.png
```

Preferir:

```text
E01_creacion_bd.png
E02_ingesta.png
E03_perfilado_nulos.png
E04_validacion_tipos.png
E05_calidad.png
```

Una evidencia debe permitir responder:

- qué demuestra;
- qué script la generó;
- qué resultado se esperaba;
- si el resultado fue correcto.

---

# 30. Flujo Git/GitHub oficial

## 30.1 Rama `main`

`main` representa la versión estable.

### Regla

> **No se trabaja directamente sobre `main`.**

Actualmente `main` está protegida mediante ruleset.

Configuración base:

- Pull Request requerido;
- 1 aprobación requerida;
- resolución de conversaciones antes de merge;
- force push bloqueado;
- eliminación de la rama protegida restringida.

---

# 31. Tipos de ramas

Formato:

```text
tipo/descripcion-corta
```

Tipos principales:

```text
feature/
fix/
docs/
refactor/
experiment/
```

Ejemplos:

```text
feature/perfilado-postgresql
feature/etl-metrobus
fix/codificacion-estaciones
docs/decisiones-limpieza
refactor/etl-metro
experiment/arbol-demanda
```

Evitar:

```text
eric
eden
yariel
rama1
prueba
avance
nuevo
final
```

Las ramas representan **trabajo**, no personas.

---

# 32. Flujo de trabajo por tarea

## Antes de empezar

```bash
git switch main
git pull
```

## Crear una rama

```bash
git switch -c feature/nombre-tarea
```

## Trabajar

Revisar frecuentemente:

```bash
git status
```

## Preparar cambios

Preferir agregar explícitamente:

```bash
git add ruta/del/archivo
```

o varios archivos relacionados.

## Commit

```bash
git commit -m "tipo: descripcion"
```

## Publicar rama

Primera vez:

```bash
git push -u origin feature/nombre-tarea
```

Después:

```bash
git push
```

## GitHub

1. Abrir Pull Request hacia `main`.
2. Explicar cambio.
3. Relacionar Issue.
4. Solicitar revisión.
5. Resolver comentarios.
6. Obtener aprobación.
7. Hacer merge.
8. Actualizar `main` local.

Después del merge:

```bash
git switch main
git pull
```

---

# 33. Convención de commits

Se utilizará una convención simple inspirada en Conventional Commits.

| Prefijo | Uso |
|---|---|
| `feat:` | funcionalidad nueva |
| `fix:` | corrección |
| `docs:` | documentación |
| `data:` | metadatos/diccionarios/datos versionables |
| `refactor:` | reorganización sin cambio funcional |
| `test:` | pruebas o validaciones |
| `chore:` | mantenimiento/configuración |

Ejemplos:

```text
feat: agrega perfilado de datos en PostgreSQL
fix: corrige codificacion de estaciones
docs: documenta decisiones de limpieza
data: actualiza diccionario de variables
test: valida ausencia de afluencias negativas
chore: actualiza estructura de practica 2
```

Evitar:

```text
cambios
avance
hola
ya quedo
final
final2
```

---

# 34. Pull Requests

Todo Pull Request debe responder:

## ¿Qué cambia?

Descripción concreta.

## ¿Por qué?

Relación con:

- Issue;
- práctica;
- fase CRISP-DM;
- problema técnico.

## ¿Cómo se validó?

Ejemplo:

- conteos;
- consultas;
- capturas;
- pruebas;
- comparación antes/después.

## ¿Qué archivos afecta?

Indicar componentes relevantes.

## ¿Existen decisiones metodológicas?

Si sí, documentarlas.

---

# 35. Issues

Todo trabajo que tenga entidad propia debe convertirse en Issue cuando sea útil.

Ejemplo:

```text
Título:
Implementar perfilado inicial en PostgreSQL

Responsable:
Eric

Labels:
sql
data-quality
practica-02

Objetivo:
Cuantificar nulos, duplicados, dominios y cobertura.

Definition of Done:
- script reproducible
- resultados documentados
- evidencia
- PR revisado
```

---

# 36. Milestones

Cuando resulte útil se crearán milestones como:

```text
Práctica 2
Práctica 3
...
Proyecto final
```

Un milestone representa una entrega o hito, no una persona.

---

# 37. Tags

Los tags congelan hitos importantes.

Convención:

```text
practica-01-entregada
practica-02-entregada
practica-03-entregada
...
v1.0.0
```

`v1.0.0` se reservará para una versión final estable del proyecto semestral.

---

# 38. Reglas prohibidas o de alto riesgo

## No hacer

```bash
git push --force origin main
```

No borrar `main`.

No trabajar directamente en `main`.

No subir datasets RAW grandes.

No subir credenciales.

No reescribir historial compartido sin acuerdo.

No resolver conflictos borrando arbitrariamente cambios de otra persona.

No hacer commits masivos de archivos no relacionados.

No usar archivos `final_final_ahora_si`.

---

# 39. Protocolo ante conflictos Git

Si ocurre un conflicto:

1. no entrar en pánico;
2. no usar `--force`;
3. identificar archivos en conflicto;
4. comprender ambos cambios;
5. hablar con el autor si la decisión no es obvia;
6. resolver contenido;
7. validar;
8. agregar archivos resueltos;
9. completar merge/rebase según el caso;
10. documentar si afectó lógica o datos.

En caso de duda, detenerse antes de ejecutar comandos destructivos.

---

# 40. Definition of Done — Tarea técnica

Una tarea no está terminada solo porque “corre”.

Debe cumplir, cuando aplique:

- [ ] alcance definido;
- [ ] código o SQL reproducible;
- [ ] no modifica RAW indebidamente;
- [ ] entradas identificadas;
- [ ] salidas identificadas;
- [ ] validaciones ejecutadas;
- [ ] resultados revisados;
- [ ] documentación actualizada;
- [ ] evidencia disponible;
- [ ] commit descriptivo;
- [ ] Pull Request abierto;
- [ ] revisión completada;
- [ ] conversaciones resueltas;
- [ ] merge realizado.

---

# 41. Definition of Done — Transformación de datos

- [ ] problema cuantificado;
- [ ] causa investigada;
- [ ] regla definida;
- [ ] transformación reproducible;
- [ ] filas antes/después verificadas;
- [ ] pérdida de información evaluada;
- [ ] decisión documentada;
- [ ] evidencia guardada;
- [ ] resultado validado.

---

# 42. Definition of Done — Modelo

- [ ] pregunta predictiva/descriptiva explícita;
- [ ] target definido si aplica;
- [ ] features documentadas;
- [ ] partición documentada;
- [ ] fuga de datos revisada;
- [ ] línea base;
- [ ] hiperparámetros registrados;
- [ ] métricas apropiadas;
- [ ] interpretación;
- [ ] limitaciones;
- [ ] reproducibilidad;
- [ ] comparación con alternativas cuando aplique.

---

# 43. Definition of Done — Práctica

Antes de declarar una práctica terminada:

- [ ] instrucciones revisadas;
- [ ] todos los incisos respondidos;
- [ ] datos correctos;
- [ ] scripts ordenados;
- [ ] evidencias completas;
- [ ] documentación consistente;
- [ ] reporte terminado;
- [ ] nombres y equipo correctos;
- [ ] resultados reproducibles;
- [ ] README de la práctica actualizado;
- [ ] PR integrado a `main`;
- [ ] `main` validada;
- [ ] tag de entrega creado cuando corresponda.

---

# 44. Criterios de éxito del proyecto

## Datos

- trazabilidad RAW → CLEAN;
- fuente documentada;
- granularidad explícita;
- transformaciones reproducibles;
- calidad cuantificada;
- integración controlada.

## Ingeniería

- scripts reproducibles;
- repositorio ordenado;
- historial comprensible;
- ausencia de credenciales;
- dependencias documentadas.

## Analítica

- técnicas coherentes con la pregunta;
- métricas apropiadas;
- resultados interpretables;
- comparación razonable;
- limitaciones explícitas.

## Académico

El equipo debe poder justificar:

- procedencia de datos;
- selección de fuentes;
- granularidad;
- decisiones de limpieza;
- integración;
- modelo dimensional;
- variables;
- técnicas de minería;
- evaluación;
- interpretación;
- limitaciones.

---

# 45. Entregables finales obligatorios

El equipo debe prepararse para entregar:

## 1. Datos recolectados originales

Formato esperado:

```text
ZIP
```

Debe preservar los archivos originales utilizados.

## 2. Código fuente de ETL y modelo de minería

Formato esperado:

```text
ZIP
```

Debe permitir identificar:

- ingestión;
- limpieza;
- integración;
- preparación;
- modelado;
- evaluación.

## 3. Presentación

Formato esperado:

- PPT / PPTX;
- PDF.

Objetivo operativo:

- aproximadamente 10 diapositivas según lineamiento del curso.

## 4. Reporte final

Formatos:

- PDF;
- Word.

Debe documentar el proceso completo y justificar decisiones.

## 5. Exposición grabada

Formato:

- MP4.

Duración máxima:

- 7 minutos.

---

# 46. Productos de apoyo del proyecto

Además de los cinco entregables principales, el desarrollo puede producir:

- base histórica;
- modelo dimensional;
- consultas OLAP;
- tablero;
- diccionarios;
- metadatos;
- scripts de auditoría;
- notebooks;
- modelos;
- resultados de evaluación;
- evidencias técnicas.

---

# 47. Preparación para defensa técnica

Todo integrante debe poder explicar, al menos:

### Datos

- de dónde vienen;
- quién los publica;
- cuándo se descargaron;
- cuántos registros tienen;
- qué representa una fila;
- qué periodo cubren;
- qué variables contienen.

### Calidad

- qué problemas se encontraron;
- cómo se detectaron;
- qué se corrigió;
- qué se conservó;
- por qué.

### Integración

- qué claves se utilizaron;
- qué granularidad se eligió;
- qué información se pierde o conserva;
- cómo se manejaron periodos distintos.

### Modelado

- por qué se eligió una técnica;
- qué variable se predice o describe;
- qué significan las métricas;
- cómo se evitó leakage;
- qué limitaciones tiene el modelo.

### Resultados

- qué hallazgos son descriptivos;
- qué hallazgos son predictivos;
- qué NO puede concluirse;
- qué utilidad potencial tienen.

---

# 48. Jerarquía de fuentes de verdad

Cuando exista conflicto entre documentos, utilizar este orden:

1. **Instrucción vigente del profesor para la entrega actual.**
2. **Programa oficial y material de la Unidad de Aprendizaje.**
3. **Entregables previamente aprobados/entregados.**
4. **Decisiones técnicas documentadas por el equipo.**
5. **Este README.**

Si una fuente superior cambia una decisión, este README debe actualizarse.

Nunca se debe mantener una regla del README si contradice una instrucción posterior del profesor.

---

# 49. Estado global del proyecto

| Componente | Estado |
|---|---|
| Repositorio Git local | ✅ Configurado |
| Repositorio GitHub público | ✅ Configurado |
| `main` protegida | ✅ Configurada |
| Colaboradores | ✅ Invitados |
| Tag Práctica 1 | ✅ `practica-01-entregada` |
| Tag Práctica 2 | ✅ `practica-02-entregada` |
| Práctica 1 | ✅ Entregada |
| Práctica 2 | ✅ Entregada |
| Prácticas 3 y 4 | Entregadas |
| [Práctica 5](practica05/) | Reporte y resultados publicados |
| [Práctica 6](practica06/) | Entrega documental publicada. MP4 pendiente |
| Comprensión del problema | ✅ Avanzada |
| Comprensión de datos Metro | ✅ Avanzada |
| Comprensión de datos Metrobús | ✅ Avanzada |
| ETL Metro | ✅ Baseline RAW → STAGING → TYPED → CLEAN validado |
| ETL Metrobús | ✅ RAW → STAGING → PERFILADO → TYPED → CLEAN → VALIDACIÓN |
| Compatibilidad Metro ↔ Metrobús | ✅ Validada |
| Checkpoint multisistema final | ✅ Validado para los seis sistemas |
| Integración física en la ventana común | ✅ 70,844 claves en `proyecto.afluencia_diaria_multisistema` |
| [Base histórica multisistema](proyecto/docs/base_historica_multisistema.md) | ✅ 168,053 claves validadas en `proyecto.afluencia_diaria_historica`, de las cuales 150,572 tienen afluencia y 17,481 conservan `NULL` |
| [Modelo dimensional / OLAP](proyecto/docs/modelo_dimensional_multisistema.md) | ✅ Estrella implementada y conciliada en PostgreSQL. Dos consultas OLAP verificadas en DBeaver. |
| Modelado | K-means y árbol de regresión documentados |
| Evaluación | Comparación frente a referencias semanales en la prueba de 2026 |
| Entregables finales | [Materiales publicados y MP4 pendiente](practica06/) |

## Estado por sistema de transporte

| Sistema | Comprensión | RAW | STAGING | TYPED | CLEAN | Validación | Contrato | Estado |
|---|---|---|---|---|---|---|---|---|
| Metro | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | Baseline validado |
| Metrobús | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | Pipeline individual validado |
| RTP | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | Pipeline validado; compatibilidad con restricciones |
| Cablebús | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | Pipeline individual validado; compatibilidad aprobada |
| Trolebús | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | Pipeline individual validado; compatibilidad aprobada |
| Tren Ligero | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | ☑ | Pipeline individual validado; compatibilidad aprobada con restricción semántica |
---

# 50. Roadmap semestral

```text
Práctica 1
Definición + comprensión + baseline Metro
        ↓
Práctica 2
Preparación / SQL / calidad / reproducibilidad
        ↓
Iteración 1 — Metro
Baseline validado
        ↓
Iteración 2 — Metrobús
Comprensión + preparación + validación
        ↓
Checkpoint Metro ↔ Metrobús
Compatibilidad semántica y granularidad común
        ↓
Iteración 3 — RTP
Pipeline + compatibilidad multisistema
        ↓
Iteración 4 — Cablebús
Pipeline + compatibilidad multisistema
        ↓
Iteración 5 — Trolebús
Pipeline + compatibilidad multisistema
        ↓
Iteración 6 — Tren Ligero
Pipeline + compatibilidad multisistema
        ↓
6 SISTEMAS INDIVIDUALES VALIDADOS
        ↓
CHECKPOINT MULTISISTEMA FINAL
        ↓
Homologación e integración física multisistema
        ↓
Base histórica
        ↓
Modelo dimensional
        ↓
OLAP
        ↓
EDA consolidado
        ↓
Minería de datos
        ↓
Evaluación
        │
        ▼
Interpretación
        │
        ▼
Reporte + presentación + código + datos + video
```

Este roadmap puede modificarse conforme el profesor defina las prácticas reales.

---

# 51. Mantenimiento de este README

El README debe actualizarse cuando cambie:

- estado de una práctica;
- fuente de datos;
- arquitectura;
- herramienta;
- alcance;
- pregunta de minería;
- modelo;
- entregable;
- convención Git;
- responsable;
- decisión metodológica importante.

La actualización debe hacerse mediante rama:

```text
docs/...
```

y Pull Request.

---

# 52. Regla de oro del Equipo 13

> **Si un resultado no puede rastrearse desde su fuente, reproducirse mediante código y justificarse metodológicamente, todavía no está terminado.**

---

# 53. Resumen operativo para cada sesión de trabajo

Antes de empezar:

```bash
git switch main
git pull
```

Crear o cambiar a la rama de la tarea.

Durante el trabajo:

```bash
git status
```

Antes de commit:

- revisar archivos;
- validar resultados;
- confirmar que no haya RAW ni secretos.

Después:

```bash
git add ...
git commit -m "tipo: descripcion"
git push
```

En GitHub:

- Pull Request;
- revisión;
- resolver conversaciones;
- aprobación;
- merge.

Después del merge:

```bash
git switch main
git pull
```

---

# 54. Estado del documento

**Documento:** README maestro operativo
**Proyecto:** Inteligencia de demanda de los principales sistemas de transporte público de la Ciudad de México
**Equipo:** 13
**Periodo:** 2026-B
**Estado:** Activo — debe mantenerse durante todo el semestre
