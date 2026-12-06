# Protocolo del primer árbol de regresión de afluencia

## Pregunta y horizonte

¿En qué sistemas un árbol de regresión reduce el error absoluto medio al
estimar, con un día de anticipación, la afluencia de una unidad operativa?

Para cada fecha objetivo t, se simula una estimación al cierre de t−1.
La variable objetivo es la afluencia observada en t para esa unidad y sistema.

## Información utilizada

Los predictores son el sistema, la unidad operativa identificada dentro del
sistema, el día de la semana y el mes de la fecha objetivo, y las afluencias
de la misma unidad en t−7, t−14, t−21 y t−28.

La evaluación es retrospectiva. El archivo histórico permite conocer la fecha
de cada observación. La disponibilidad de esos valores en la fecha simulada
de emisión queda pendiente de comprobar con las fechas de publicación.

## Entrenamiento y validación

- Entrenamiento: 45,041 observaciones, del 8 de enero de 2022 al 31 de diciembre de 2024.
- Validación: 15,642 observaciones de 2025, con objetivo y rezago semanal conocidos.
- Prueba final reservada: enero a julio de 2026.
- La preparación de predictores y el ajuste del árbol utilizan únicamente entrenamiento.
- Se conservan las filas con rezagos de 14, 21 o 28 días ausentes y se distinguen de los ceros observados.

## Criterio de comparación

Se calcula el MAE por sistema sobre las mismas observaciones de validación
que tienen pronóstico de referencia. Para Metrobús, la referencia es la
mediana de los rezagos semanales disponibles entre 7 y 28 días. Para los
otros cinco sistemas, es la afluencia de siete días antes. El árbol mejora
la referencia de un sistema cuando obtiene un MAE menor en esas mismas filas.

## Selección del método y protocolo de prueba final

Elegimos el método con menor error absoluto medio (MAE) anual por sistema en la
validación de 2025. Calculamos el MAE sobre las mismas filas para ambos métodos.
El desglose mensual se usó para interpretar la estabilidad del resultado.

| Sistema | Método seleccionado para 2026 |
|---|---|
| Cablebús | Afluencia de la misma unidad siete días antes |
| Metro | Afluencia de la misma unidad siete días antes |
| Metrobús | Mediana de los rezagos disponibles de 7, 14, 21 y 28 días |
| RTP | Afluencia de la misma unidad siete días antes |
| Tren Ligero | Árbol de regresión entrenado con los seis sistemas |
| Trolebús | Afluencia de la misma unidad siete días antes |

En Tren Ligero, el árbol redujo el MAE de 9,311.65 a 8,923.92 en 2025
(4.16 %) y obtuvo menor error en siete de doce meses. Abril fue decisivo para
la ventaja anual. En RTP, el MAE del árbol fue 15.44 % mayor que el de la
referencia semanal.

### Ajuste y evaluación previstos

1. Ajustaremos de nuevo el pipeline completo con las 60,683 filas de los seis
   sistemas disponibles para entrenamiento y validación hasta el 31 de
   diciembre de 2025. Conservaremos las variables y la configuración evaluadas:
   criterio de error cuadrático, profundidad máxima de 8, mínimo de 30
   observaciones por hoja y semilla 42. La codificación de categorías y la
   imputación se ajustarán con esas mismas filas.
2. Evaluaremos pronósticos diarios a un día para el periodo del 1 de enero al
   31 de julio de 2026. Para cada fecha usaremos el calendario y los rezagos
   de la misma unidad correspondientes a fechas anteriores. El árbol se
   ajustará una sola vez antes de la prueba. La evaluación es retrospectiva
   y supone que los rezagos utilizados estaban disponibles al emitir cada
   pronóstico.
3. Reportaremos por sistema el MAE, el número de filas evaluadas y la
   cobertura respecto de las filas con afluencia objetivo conocida. En Tren
   Ligero compararemos el árbol con la referencia semanal sobre las mismas
   filas para determinar si la mejora observada en 2025 se mantiene en 2026.

## Resultado de la prueba final · Enero a julio de 2026

La selección del método por sistema quedó registrada en el commit `d0a2f00`
antes de evaluar la muestra de prueba. Reajustamos el árbol con las 60,683
observaciones de los seis sistemas disponibles hasta diciembre de 2025.
Evaluamos la regla seleccionada sobre 9,262 de las 9,320 observaciones
con afluencia conocida (99.38 % de cobertura). Se excluyeron 44 observaciones
de RTP y 14 de Trolebús por carecer del antecedente de siete días.

| Sistema | Filas | Método elegido | MAE de referencia | MAE elegido |
|---|---:|---|---:|---:|
| Cablebús | 636 | Afluencia de siete días antes | 4,493.07 | 4,493.07 |
| Metro | 2,544 | Afluencia de siete días antes | 23,660.48 | 23,660.48 |
| Metrobús | 1,484 | Mediana de rezagos semanales disponibles | 18,749.18 | 18,749.18 |
| RTP | 1,310 | Afluencia de siete días antes | 8,523.81 | 8,523.81 |
| Tren Ligero | 212 | Árbol de regresión | 15,312.84 | 13,600.80 |
| Trolebús | 3,076 | Afluencia de siete días antes | 3,432.83 | 3,432.83 |

En Tren Ligero, el árbol redujo el MAE respecto de la referencia semanal
en 4.16 % durante la validación de 2025 y en 11.18 % durante la prueba
de enero a julio de 2026. En los otros cinco sistemas se aplicó la referencia
seleccionada durante la validación. La evaluación es retrospectiva y supone
que los rezagos estaban disponibles al emitir cada pronóstico.

[Notebook de entrenamiento, validación y prueba](../notebooks/arbol_afluencia_diaria.ipynb)