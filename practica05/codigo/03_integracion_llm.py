import json, urllib.request, urllib.error
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
INTERP = BASE / "interpretacion"
OLLAMA_URL = "http://localhost:11434/api/generate"
MODELO = "qwen2.5:7b"  # Cambia al tag exacto que tengas en `ollama list`

def consultar_ollama(prompt):
    payload = json.dumps({"model": MODELO, "prompt": prompt, "stream": False}).encode("utf-8")
    req = urllib.request.Request(OLLAMA_URL, data=payload, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as resp:
        return json.loads(resp.read().decode("utf-8"))["response"]

for nombre in ["prompt_llm_correlaciones.txt", "prompt_llm_modelos.txt"]:
    ruta_prompt = INTERP / nombre
    texto = ruta_prompt.read_text(encoding="utf-8")
    salida = INTERP / nombre.replace("prompt_", "respuesta_")
    try:
        print(f"Consultando {MODELO} para {nombre}...")
        resp = consultar_ollama(texto)
        salida.write_text(resp, encoding="utf-8")
        print(f"OK -> Guardado en {salida.name}")
    except Exception as e:
        print(f"No se pudo conectar a Ollama ({e}). Usa {ruta_prompt} manualmente en Qwen web.")