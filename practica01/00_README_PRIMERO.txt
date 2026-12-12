PRÁCTICA 1 · MINERÍA DE DATOS · 2026-B

Proyecto:
Inteligencia de demanda de los principales sistemas
de transporte público de la Ciudad de México.

Integrantes:
- Yariel Navarrete Flores
- Eric Nava Villar
- Edén Uribe Sánchez

SOFTWARE:
- PostgreSQL
- DBeaver
- Tableau

REPRODUCCIÓN DE LA PRÁCTICA 1

1. Recuperar los dos CSV del Metro con 01_Datos_Originales/README.txt.
   Consultar los diccionarios en 02_Diccionarios/.
2. Seguir 03_Base_de_Datos/README_Base_de_Datos.txt para crear el esquema
   practica01 e importar los CSV en una base de reproducción.
3. Ejecutar 04_SQL/01_validacion_importacion.sql. El script comprueba
   los conteos y las fechas después de la importación.
4. Ejecutar 04_SQL/02_auditoria_calidad.sql y revisar las incidencias.
5. Ejecutar 04_SQL/03_limpieza_tableau.sql y después
   04_SQL/04_resumen_procesamiento.sql.
6. Abrir 05_Tableau/Practica01_Afluencia_Metro.twbx y confirmar la conexión
   de PostgreSQL al esquema practica01.

CONTROLES

Metro Simple conserva 1,180,920 filas en RAW y CLEAN. El resumen analítico
sin colisiones contiene 1,180,858. Las 62 filas marcadas siguen en CLEAN.
Metro Desglosada contiene 1,192,230 filas originales.

El reporte se encuentra en 07_Reporte/ y las diapositivas en 08_Presentacion/.
Esta práctica trabaja con el Metro. Para revisar el proyecto de seis sistemas
consulta ../proyecto/README.md y la entrega en ../practica06/README.md.
