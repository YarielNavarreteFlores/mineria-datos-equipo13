Motor:
PostgreSQL

Base utilizada durante la práctica:
mineria_datos_2026b

Esquema:
practica01

Tablas RAW:
- metro_simple_raw
- metro_desglosada_raw

Tablas generadas posteriormente:
- metro_simple_clean
- metro_desglosada_clean
- resumen_procesamiento

CONFIGURACIÓN INICIAL

Usar una base de reproducción sin tablas previas de practica01.
El script de esquema elimina las tablas RAW si ya existen. El script
de limpieza crea tablas e índices nuevos. No repetirlos sobre la base
de trabajo del equipo.

1. Conectarse a la base de reproducción en PostgreSQL y ejecutar
   esquema_practica01.sql desde este directorio.
2. Recuperar los originales según ../01_Datos_Originales/README.txt.
3. En DBeaver importar cada CSV con encabezado, coma y UTF-8.
   Comprobar el orden de las columnas antes de confirmar la importación.

   ../01_Datos_Originales/datos_metro_simple_raw.csv
   Destino practica01.metro_simple_raw
   Columnas fecha, anio, mes, linea, estacion, afluencia

   ../01_Datos_Originales/datos_metro_desglosada_raw.csv
   Destino practica01.metro_desglosada_raw
   Columnas fecha, mes, anio, linea, estacion, tipo_pago, afluencia

4. Ejecutar ../04_SQL/01_validacion_importacion.sql. Comprobar 1,180,920
   filas de Simple y 1,192,230 de Desglosada antes de continuar con los
   scripts 02, 03 y 04. Consultar ../00_README_PRIMERO.txt.

CONEXIÓN UTILIZADA


Host: localhost
Puerto: 5432
Base de datos: mineria_datos_2026b
Esquema: practica01
Usuario: postgres

Nota:
La contraseña no se incluye por razones de seguridad.
Cada usuario debe utilizar sus propias credenciales locales.


TABLEAU

El archivo .twbx conserva una conexión a PostgreSQL.
Al abrirlo en otro equipo puede solicitar autenticación.

Antes de abrir Tableau:
1. Reconstruir la base de datos.
2. Verificar que PostgreSQL esté activo.
3. Confirmar la conexión al esquema practica01.
4. Ingresar las credenciales locales cuando Tableau las solicite.

La restauración de la base histórica final se documenta en ../../practica06/README.md.
