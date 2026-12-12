Proyecto:
Inteligencia de demanda de los principales sistemas
de transporte público de la Ciudad de México

Fuente:
Portal de Datos Abiertos de la Ciudad de México

Organización:
Secretaría de Movilidad (SEMOVI)

Conjunto:
Afluencia diaria del Metro CDMX

Fecha de descarga:
17/09/2026

Recursos descargados:
- Afluencia Diaria del Metro (Simple)
- Afluencia Diaria del Metro (Desglosada)
- Diccionario de Datos (Afluencia simple)
- Diccionario de Datos (Afluencia desglosada)

RECUPERACIÓN DE LOS CSV

Los originales se distribuyen en dos partes desde ../../practica06/.
Seguir ../../practica06/README.md y extraer del ZIP reconstruido los
dos archivos de la carpeta metro/ en este directorio.

Archivo                                  Filas       Periodo
datos_metro_simple_raw.csv             1,180,920    2010-01-01 a 2026-07-31
datos_metro_desglosada_raw.csv         1,192,230    2021-01-01 a 2026-07-31

Comparar tamaño y SHA-256 con el manifiesto del Metro en
../../proyecto/data/metadata/metro/manifest_fuentes_metro.csv.
Conservar los originales sin editar. Los diccionarios se consultan en
../02_Diccionarios/. Para la carga seguir ../03_Base_de_Datos/README_Base_de_Datos.txt.

La práctica 1 usa estos archivos en su carpeta local. El ETL semestral
los lee desde proyecto/data/raw/metro/ en la raíz del repositorio.
