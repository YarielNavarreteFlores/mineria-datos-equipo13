# Práctica 2 — Ingesta, limpieza y EDA

[Inicio](../README.md) · [Reporte PDF](reporte/Reporte_Practica_2_Equipo13.pdf) · [Word](reporte/Reporte_Practica_2_Equipo13.docx) · [Continuar a P3](../practica03/README.md)

Minería de Datos · Licenciatura en Ciencia de Datos · ESCOM-IPN · 2026-B

## Equipo 13

- Navarrete Flores Yariel — Coordinación y análisis de datos
- Nava Villar Eric — Ingeniero de datos / Arquitecto
- Uribe Sánchez Edén — Machine Learning / Visualizador

## Objetivo

Implementar un proceso reproducible de inspección, ingesta, limpieza,
tipado, consolidación y análisis exploratorio sobre archivos históricos
de COVID-19 utilizando PostgreSQL.

## Tecnología utilizada

- PostgreSQL 18.3
- psql
- DBeaver
- Python 3
- Git / GitHub
- PowerShell
- Visual Studio Code

## Fuentes y conciliación

Los CSV de vigilancia se obtienen del material del curso y se colocan localmente en `practica02/data/raw/`. El [manifiesto](data/manifest_fuentes.csv) contiene nombres, tamaños y SHA-256. Los originales de P6 corresponden al transporte y no sirven como entrada de esta práctica.

| Archivo | Filas | Columnas |
|---|---:|---:|
| `muestra200k_COVID19MEXICOLOC2022.csv` | 3,999,996 | 41 |
| `muestra200k_COVID19MEXICOLOC2022_trabajo.csv` | 1,999,998 | 41 |
| `muestra100k_COVID19MEXICOLOC2023.csv` | 99,999 | 44 |

El archivo recibido de 2022 contiene dos mitades idénticas. El [script de preparación](scripts/preparar_2022.py) comprueba ambas y genera una copia de trabajo en `data/working/`. La histórica combina esa copia con los registros de 2023. Se esperan **2,099,997 filas** en `public.covid_historica`.

## Orden de ejecución

Desde la raíz del repositorio, con Python 3 en PowerShell, ejecuta los scripts en orden y revisa los resultados de cada paso.

```powershell
python practica02/scripts/inspeccionar_fuentes.py
python practica02/scripts/preparar_2022.py
python practica02/scripts/perfilar_fuentes.py
```

1. Revisa los [scripts de PostgreSQL](sql/postgresql/). En una instalación de reproducción ejecuta `00_database.sql`, conéctate a `covid20a23sedi` y ejecuta `01_stage.sql`. Comprueba que el esquema de trabajo sea `public`.
2. Ajusta las dos rutas locales de `02_ingesta.sql` en tu copia. Usa la versión de trabajo de 2022 y el original de 2023. El script vacía las tablas de preparación y usa `\copy`. Desde la raíz, con `psql` en el PATH y el usuario local configurado, ejecuta lo siguiente.

```powershell
psql -X -h localhost -p 5432 -d covid20a23sedi -v ON_ERROR_STOP=1 -f practica02/sql/postgresql/02_ingesta.sql
```

3. Ejecuta 03 a 08 en orden para perfilar, tipar, consolidar, auditar, explorar y validar. El paso 05 recrea la histórica. Conserva la base original si vas a repetir el proceso.
4. Comprueba que las tablas de preparación y tipadas mantengan 1,999,998 filas de 2022 y 99,999 de 2023. En la [validación final](sql/postgresql/08_validacion_final.sql) se registraron cero identificadores nulos o repetidos y cero inconsistencias de nacionalidad analizadas.

## Criterios de limpieza

Los códigos 97, 98 y 99 se interpretan según los [catálogos](../practica03/docs/Catalogos/). El centinela de fecha `9999-99-99` pasa a `NULL` al tipar. Los campos exclusivos de 2023 generan nulos estructurales en las filas de 2022. Los originales y la capa de preparación conservan los valores recibidos.

Consulta las [decisiones de limpieza](docs/decisiones_limpieza.md), los [problemas de calidad](docs/problemas_calidad.md), la [bitácora](docs/bitacora.md) y las [evidencias](evidencias/). La [Práctica 3](../practica03/README.md) toma esta histórica como entrada de la estrella que utilizan [P4](../practica04/LEEME.txt) y [P5](../practica05/README.md).
