# PostgreSQL · Reproducción del proyecto de transporte

[Proyecto](../README.md) · [Fuentes y SHA-256](../data/metadata/README.md) · [Entrega P6](../../practica06/README.md)

Los 66 scripts de este directorio trabajan en el esquema `proyecto`. El equipo utilizó la base `mineria_datos_2026b`. Las prácticas de vigilancia epidemiológica tienen otra base y otros scripts.

## Elegir el punto de partida

| Objetivo | Requisito | Pasos |
|---|---|---|
| Revisar una base ya cargada | Tabla histórica disponible | Ejecutar los controles de lectura de abajo. |
| Recuperar la histórica en una instalación nueva | ZIP de base histórica y una base vacía | Seguir la [restauración de P6](../../practica06/README.md). Se puede continuar con la estrella y las muestras. |
| Auditar desde los CSV | Ocho originales y otra base vacía | Ejecutar preparación por sistema, compatibilidad, integración, estrella y análisis, en ese orden. |

**Precaución.** Las ingestas vacían tablas de preparación con `TRUNCATE`. Las creaciones y cargas iniciales esperan destinos nuevos o vacíos. No repitas la carga sobre el respaldo restaurado o la base de la demostración.

## Controles de lectura

```sql
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT (fecha, sistema, unidad_operativa)) AS claves,
       COUNT(afluencia) AS con_afluencia,
       COUNT(*) FILTER (WHERE afluencia IS NULL) AS sin_afluencia,
       COUNT(DISTINCT sistema) AS sistemas
FROM proyecto.afluencia_diaria_historica;

SELECT COUNT(*) AS filas_comunes, COUNT(DISTINCT fecha) AS dias,
       COUNT(*) FILTER (WHERE afluencia IS NULL) AS sin_afluencia
FROM proyecto.afluencia_diaria_historica
WHERE fecha BETWEEN DATE '2022-01-01' AND DATE '2026-07-31';

SELECT sistema, estado_calidad, COUNT(*) AS claves
FROM proyecto.afluencia_diaria_historica
WHERE afluencia IS NULL
GROUP BY sistema, estado_calidad
ORDER BY sistema, estado_calidad;
```

La primera consulta debe devolver 168,053 filas y claves, 150,572 valores conocidos, 17,481 nulos y seis sistemas. La segunda identifica 70,844 filas, 1,673 días y 223 nulos. La tercera debe coincidir con los [cuatro grupos de incidencias](../data/README.md). Estos controles permiten revisar el respaldo sin reconstruir las fuentes.

## Reconstrucción desde los originales

### 1. Preparación por sistema

Verifica los [ocho CSV](../data/metadata/README.md) dentro de `proyecto/data/raw/`. Desde la raíz del repositorio, crea el esquema una sola vez con [00_schema_proyecto.sql](ingestion/00_schema_proyecto.sql). Ejecuta cada archivo completo. Los scripts 02 usan `\copy` de **psql** y leen las rutas desde el directorio actual del cliente.

Ejemplo para Metro en Git Bash o Linux, con una conexión local ya configurada y una base de reproducción vacía. Ajusta la base y el usuario a tu instalación.

```bash
export PGDATABASE=mineria_datos_2026b
export PGUSER=postgres
psql -X -v ON_ERROR_STOP=1 -f proyecto/sql/ingestion/00_schema_proyecto.sql
psql -X -v ON_ERROR_STOP=1 -f proyecto/sql/ingestion/metro/01_stage_metro.sql
psql -X -v ON_ERROR_STOP=1 -f proyecto/sql/ingestion/metro/02_ingesta_metro.sql
```

Completa los pasos 03 a 06 de Metro. Repite 01 a 06 para los otros sistemas. En cada carpeta usa el sufijo indicado en la tabla.

| Orden | Carpeta | Resultado |
|---|---|---|
| 01 y 02 | [ingestion/](ingestion/) | Tablas de preparación y carga de CSV. |
| 03 | [quality/](quality/) | Perfil de tipos, faltantes, dominios y posibles colisiones. |
| 04 y 05 | [integration/](integration/) | Conversión de tipos y limpieza con reglas por sistema. |
| 06 | [quality/](quality/) | Conciliación de capas y validación individual. |

| Sufijo | Ingesta | Perfil y validación | Tipado y limpieza |
|---|---|---|---|
| `metro` | [01–02](ingestion/metro/) | [03 y 06](quality/metro/) | [04–05](integration/metro/) |
| `metrobus` | [01–02](ingestion/metrobus/) | [03 y 06](quality/metrobus/) | [04–05](integration/metrobus/) |
| `rtp` | [01–02](ingestion/rtp/) | [03 y 06](quality/rtp/) | [04–05](integration/rtp/) |
| `cablebus` | [01–02](ingestion/cablebus/) | [03 y 06](quality/cablebus/) | [04–05](integration/cablebus/) |
| `trolebus` | [01–02](ingestion/trolebus/) | [03 y 06](quality/trolebus/) | [04–05](integration/trolebus/) |
| `tren_ligero` | [01–02](ingestion/tren_ligero/) | [03 y 06](quality/tren_ligero/) | [04–05](integration/tren_ligero/) |

Compara los conteos de cada capa con el [inventario de fuentes](../data/metadata/README.md). Investiga las diferencias antes de avanzar. No elimines ceros, valores extremos o colisiones por defecto.

### 2. Compatibilidad y ventana común

1. Ejecuta [quality/compatibilidad/](quality/compatibilidad/) del 01 al 07. Los primeros cinco documentan la incorporación progresiva de sistemas. El 06 comprueba el conjunto completo y el 07 reconcilia la afluencia por clave.
2. Revisa el [contrato multisistema](../docs/checkpoint_multisistema_final.md). El identificador incluye siempre sistema y unidad, además de la fecha.
3. Ejecuta [integration/multisistema/](integration/multisistema/) del 01 al 03 para crear, cargar y conciliar `proyecto.afluencia_diaria_multisistema`. Espera 70,844 claves distintas. Las 223 restricciones de RTP conservan su valor nulo.

### 3. Cobertura histórica

En [integration/historico/](integration/historico/) ejecuta los archivos del 01 al 07 en orden.

| Script | Función |
|---|---|
| `01_inventario_cobertura_historica.sql` | Identifica la cobertura de cada sistema y recurso dentro y fuera de la ventana común. |
| `02_candidato_historico.sql` | Construye el candidato histórico y comprueba los estados de calidad y la precisión de la afluencia. |
| `03_reconciliar_ventana_comun.sql` | Compara el candidato con la tabla multisistema dentro de la ventana común. |
| `04_reconciliar_fuera_de_ventana.sql` | Contrasta las claves, la afluencia y la calidad fuera de la ventana común. |
| `05_crear_afluencia_diaria_historica.sql` | Crea la tabla histórica con su clave primaria y sus restricciones. |
| `06_carga_inicial_historica.sql` | Realiza la carga inicial sobre el destino vacío. |
| `07_validar_tabla_historica.sql` | Compara la tabla cargada con el candidato histórico por sistema. |

El [control 07](integration/historico/07_validar_tabla_historica.sql) reconstruye el candidato desde las tablas CLEAN. Requiere el ETL por sistema. Comprueba por separado los seis sistemas y exige cero claves faltantes, sobrantes o diferentes en afluencia, calidad y procedencia. Consulta la [conciliación documentada](../docs/base_historica_multisistema.md).

## Estrella, OLAP y muestras

| Archivos | Qué se necesita y qué comprobar |
|---|---|
| [OLAP 01–03](olap/) | Desde la histórica, crear las dimensiones de fecha, unidad y calidad y cargar `proyecto.hecho_afluencia_unidad_dia`. Se esperan 168,053 hechos. |
| [OLAP 04](olap/04_conciliar_estrella_historica.sql) | Comparar estrella e histórica por sistema. Las cinco columnas de discrepancias deben valer cero. |
| [OLAP 05](olap/05_conciliar_ventana_comun.sql) | Requiere además `proyecto.afluencia_diaria_multisistema`. Si solo restauraste la histórica, omite esta comprobación hasta tener la tabla común. |
| [OLAP 06–07](olap/) | Consultar promedios por tipo de día y variación mensual por unidad sobre la estrella. |
| [EDA 01–04](eda/) | Consultar evolución, brechas, dispersión y señales inusuales sobre la estrella. Contrastar con el [análisis exploratorio](../docs/analisis_exploratorio_multisistema.md). |
| [EDA 05](eda/05_muestra_metro_2024.sql) | Solo requiere la histórica. Verificar 366 días por línea en la primera consulta. Exportar únicamente la segunda, con columnas `fecha,linea,afluencia` y 4,392 filas, a `proyecto/data/processed/clustering_metro/metro_linea_dia_2024.csv`. |

Para el árbol, usa los archivos **dentro del [ZIP de código de P6](../../practica06/P6_Equipo13_Codigo_Fuente.zip)**. La carpeta `proyecto/sql/modelado/` del paquete incluye las dos consultas de exportación y el comparador. Ambas consultas parten de la histórica. Guarda los resultados con encabezados, fechas ISO, codificación UTF-8, coma como separador, punto decimal y campos vacíos para nulos.

| Consulta del ZIP | Nombre del resultado | Filas |
|---|---|---:|
| `01_train_validacion.sql` | `afluencia_modelado_train_validacion.csv` | 60,683 |
| `02_prueba_2026.sql` | `afluencia_modelado_prueba_2026.csv` | 9,262 |

Guarda las nuevas exportaciones en `reexportadas/` en la raíz del código extraído y conserva intactas las muestras de referencia. Ejecuta allí el comparador.

```bash
python proyecto/sql/modelado/comparar_exportaciones.py proyecto/data/processed/modelado reexportadas
```

Debe haber cero claves faltantes, adicionales o distintas. Continúa con los [notebooks y métricas](../README.md). Para consultar los controles detallados de las primeras iteraciones, revisa la [bitácora SQL anterior](https://github.com/YarielNavarreteFlores/mineria-datos-equipo13/blob/9041e65f5670f48defc3c2134372b02bc3ff4831/proyecto/sql/README.md).
