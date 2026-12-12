# Metadatos y procedencia de los ocho archivos de afluencia

[Datos y cobertura](../README.md) · [Paquete de originales](../../../practica06/README.md) · [Integración histórica](../../docs/base_historica_multisistema.md)

La Secretaría de Movilidad publica estas series en el Portal de Datos Abiertos de la Ciudad de México. El nombre de cada sistema enlaza con su ficha de procedencia. Los conteos excluyen encabezados y diccionarios. En Metro y Metrobús se muestra primero el recurso simple y después el desglosado.

| Procedencia | Filas originales | Manifiesto e inspección | Reglas y comprobación |
|---|---:|---|---|
| [Metro](metro/procedencia_metro.md) | 1,180,920 y 1,192,230 | [CSV](metro/manifest_fuentes_metro.csv) · [JSON](metro/inspeccion_fuentes_metro.json) | [Contrato](../../docs/contrato_datos_metro.md) · [Validación](../../sql/quality/metro/06_validacion_metro.sql) |
| [Metrobús](metrobus/procedencia_metrobus.md) | 54,159 y 29,386 | [CSV](metrobus/manifest_fuentes_metrobus.csv) · [JSON](metrobus/inspeccion_fuentes_metrobus.json) | [Contrato](../../docs/contrato_datos_metrobus.md) · [Validación](../../sql/quality/metrobus/06_validacion_metrobus.sql) |
| [RTP](rtp/procedencia_rtp.md) | 41,676 | [CSV](rtp/manifest_fuentes_rtp.csv) · [JSON](rtp/inspeccion_fuentes_rtp.json) | [Contrato](../../docs/contrato_datos_rtp.md) · [Validación](../../sql/quality/rtp/06_validacion_rtp.sql) |
| [Cablebús](cablebus/procedencia_cablebus.md) | 7,972 | [CSV](cablebus/manifest_fuentes_cablebus.csv) · [JSON](cablebus/inspeccion_fuentes_cablebus.json) | [Contrato](../../docs/contrato_datos_cablebus.md) · [Validación](../../sql/quality/cablebus/06_validacion_cablebus.sql) |
| [Trolebús](trolebus/procedencia_trolebus.md) | 65,013 | [CSV](trolebus/manifest_fuentes_trolebus.csv) · [JSON](trolebus/inspeccion_fuentes_trolebus.json) | [Contrato](../../docs/contrato_datos_trolebus.md) · [Validación](../../sql/quality/trolebus/06_validacion_trolebus.sql) |
| [Tren Ligero](tren_ligero/procedencia_tren_ligero.md) | 3,530 | [CSV](tren_ligero/manifest_fuentes_tren_ligero.csv) · [JSON](tren_ligero/inspeccion_fuentes_tren_ligero.json) | [Contrato](../../docs/contrato_datos_tren_ligero.md) · [Validación](../../sql/quality/tren_ligero/06_validacion_tren_ligero.sql) |

## Comprobar el corte de datos

1. Reconstruye y extrae el ZIP de originales según la [guía de P6](../../../practica06/README.md). Coloca cada carpeta en `proyecto/data/raw/`.
2. Compara nombre, tamaño en bytes y SHA-256 con el manifiesto correspondiente. Los diccionarios tienen sus propias filas. Los dos de Metro se conservan en [P1](../../../practica01/02_Diccionarios/). La columna `ruta_origen` de Metro refleja su ubicación inicial en P1.
3. Si un hash cambia, conserva ambas versiones por separado. Comprueba descarga, codificación y saltos de línea antes de repetir el ETL. Un hash idéntico acredita identidad del archivo. La ficha de procedencia documenta quién lo publicó y qué periodo cubre.

Desde la raíz del repositorio, este control de Python 3 compara los ocho archivos sin modificar los originales.

```python
from pathlib import Path
import csv
import hashlib

base = Path("proyecto/data")
verificados = set()
for manifiesto in sorted((base / "metadata").glob("*/manifest_fuentes_*.csv")):
    with manifiesto.open(encoding="utf-8-sig", newline="") as entrada:
        for fila in csv.DictReader(entrada):
            if fila["archivo"].startswith("diccionario_"):
                continue
            ruta = base / "raw" / manifiesto.parent.name / fila["archivo"]
            huella = hashlib.sha256()
            with ruta.open("rb") as fuente:
                for bloque in iter(lambda: fuente.read(1024 * 1024), b""):
                    huella.update(bloque)
            if ruta.stat().st_size != int(fila["tamano_bytes"]) or huella.hexdigest() != fila["sha256"].lower():
                raise ValueError(f"Revisar {ruta}")
            verificados.add(ruta)
if len(verificados) != 8:
    raise ValueError(f"Se esperaban ocho CSV, se verificaron {len(verificados)}")
print("Ocho archivos verificados")
```

## Interpretar los estados

El manifiesto de Metro conserva `VALIDADO`. Los otros cinco documentan la inspección inicial con `INSPECCIONADO_PENDIENTE_VALIDACION`. Ese valor corresponde al momento de generar los archivos. La validación posterior se registra en los contratos, los controles SQL y el [cierre multisistema](../../docs/checkpoint_multisistema_final.md). Los seis sistemas están integrados.

Por ejemplo, el [control de Metrobús](../../docs/checkpoint_metrobus.md) documenta 17,227 valores históricos desconocidos y 14,693 coincidencias en las claves comparables de ambas series. El manifiesto conserva la evidencia anterior a esa conciliación.

Para auditar una descarga nueva usa [inspeccionar_fuentes.py](../../etl/inspeccionar_fuentes.py) y [generar_manifest.py](../../etl/generar_manifest.py) con salidas distintas de las publicadas. Este ejemplo de Git Bash o Linux genera una inspección independiente de los dos CSV del Metro.

```bash
python proyecto/etl/inspeccionar_fuentes.py proyecto/data/raw/metro/*.csv --salida-json revision/metro.json
python proyecto/etl/generar_manifest.py --inspeccion revision/metro.json --sistema Metro --salida revision/metro.csv
```

Conserva en la nueva ficha la URL del recurso, organismo, fecha de descarga, periodo, unidad de observación y cambios detectados. Documenta cualquier dato de procedencia desconocido. Comprueba los dominios, claves y conteos de la nueva versión antes de integrarla.
