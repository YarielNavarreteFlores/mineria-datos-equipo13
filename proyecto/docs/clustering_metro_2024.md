# Perfiles semanales de afluencia del Metro de la Ciudad de México en 2024

## Pregunta y muestra

¿Qué líneas presentan perfiles semanales de afluencia similares y cómo se
agrupan las líneas de mayor demanda? Se analizaron las 12 líneas del Metro
durante los 366 días de 2024, con 4,392 observaciones únicas de fecha y línea.
La muestra se obtuvo de `proyecto.afluencia_diaria_historica`.

## Método

Para cada línea se calculó la afluencia promedio de cada día de la semana y
se dividió entre su promedio diario anual. Así se obtuvieron 12 perfiles con
siete variables cada uno. Se aplicó K-means con 50 inicializaciones y semilla
42. Entre las opciones evaluadas, dos grupos obtuvieron la mayor silueta
media (0.5193), seguidos de tres grupos (0.4620) y cuatro grupos (0.4610).

## Resultados

| Perfil | Líneas | Sábado | Domingo |
|---|---|---:|---:|
| Mayor descenso en fin de semana | 3, 5, 6, 7, 9 y 12 | 79.7 % | 51.9 % |
| Menor descenso en fin de semana | 1, 2, 4, 8, A y B | 96.9 % | 63.7 % |

Los porcentajes corresponden al promedio de los índices de las seis líneas
de cada grupo. El 100 % representa el promedio diario anual de cada línea.

![Perfiles semanales de los dos grupos de líneas del Metro en 2024](figuras/perfiles_semanales_metro_2024.png)

Las líneas 2 y 3 tuvieron los mayores promedios diarios de afluencia del año,
con 579,871.68 y 470,808.18 accesos, respectivamente. Quedaron en grupos
distintos. El sábado, la Línea 2 conservó el 98.7 % de su promedio diario
anual y la Línea 3, el 81.0 %. Esto muestra que dos líneas de alta demanda
pueden tener patrones semanales diferentes.

El análisis describe la afluencia observada en 2024. Explicar las causas de
las diferencias o determinar si los grupos se mantienen en otro año requiere
evidencia adicional.

## Reproducción

- [Consulta de extracción y control de cobertura](../sql/eda/05_muestra_metro_2024.sql)
- [Notebook de preparación, agrupamiento y visualización](../notebooks/clustering_metro_2024.ipynb)