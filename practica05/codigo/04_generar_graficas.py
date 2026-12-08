import csv
from pathlib import Path
import matplotlib.pyplot as plt
import numpy as np

BASE = Path(__file__).resolve().parents[1]
RES = BASE / "resultados"
EVID = BASE / "evidencias"
EVID.mkdir(exist_ok=True)

plt.rcParams.update({"figure.dpi": 150, "font.size": 9})

# --- Grafica 1: Top Correlaciones de Pearson ---
pares, vals = [], []
with open(RES / "correlaciones_pares.csv", encoding="utf-8") as f:
    for r in csv.DictReader(f):
        pares.append(f"{r['variable_a']} vs {r['variable_b']}")
        vals.append(float(r["pearson_r"]))

fig, ax = plt.subplots(figsize=(8.5, 5.5))
y = np.arange(len(pares))
colores = ["#b91c1c" if v >= 0.3 else "#2563eb" if v >= 0.1 else "#64748b" for v in vals]
ax.barh(y, vals, color=colores)
ax.set_yticks(y)
ax.set_yticklabels(pares)
ax.invert_yaxis()
ax.set_xlabel("Coeficiente de correlación de Pearson (r)")
ax.set_title("Correlaciones de Pearson en Apache Spark (2,099,997 registros)")
for i, v in enumerate(vals):
    ax.text(v + 0.006, i, f"{v:.4f}", va="center", fontsize=8)
ax.set_xlim(0, max(vals) + 0.08)
ax.grid(axis="x", linestyle="--", alpha=0.4)
fig.tight_layout()
fig.savefig(EVID / "01_correlaciones_pares.png")
plt.close(fig)

# --- Grafica 2: Heatmap Matriz 14x14 ---
with open(RES / "matriz_correlacion.csv", encoding="utf-8") as f:
    reader = csv.reader(f)
    headers = next(reader)[1:]
    mat = np.array([[float(x) for x in row[1:]] for row in reader])

fig, ax = plt.subplots(figsize=(9, 7.5))
im = ax.imshow(mat, cmap="coolwarm", vmin=-0.5, vmax=1.0)
ax.set_xticks(np.arange(len(headers)))
ax.set_yticks(np.arange(len(headers)))
ax.set_xticklabels(headers, rotation=45, ha="right")
ax.set_yticklabels(headers)
for i in range(len(headers)):
    for j in range(len(headers)):
        ax.text(j, i, f"{mat[i, j]:.2f}", ha="center", va="center",
                fontsize=7, color="white" if abs(mat[i, j]) > 0.55 else "black")
fig.colorbar(im, ax=ax, fraction=0.046, pad=0.04, label="Pearson r")
ax.set_title("Matriz de Correlación 14×14 — Spark MLlib (2,085,706 filas)")
fig.tight_layout()
fig.savefig(EVID / "02_matriz_correlacion_14x14.png")
plt.close(fig)

# --- Grafica 3: Comparativa de Cubos y Modelos ---
etiquetas, acc, rec, f1h, auc = [], [], [], [], []
with open(RES / "metricas_modelos.csv", encoding="utf-8") as f:
    for r in csv.DictReader(f):
        c = r["cubo"].replace("Cubo_", "C").replace("_", " ")
        a = "LR" if "Logistic" in r["algoritmo"] else "RF"
        etiquetas.append(f"{c}\n({a})")
        acc.append(float(r["accuracy"]))
        rec.append(float(r["recall_hosp"]))
        f1h.append(float(r["f1_hosp"]))
        auc.append(float(r["auc_roc"]))

x = np.arange(len(etiquetas))
w = 0.2
fig, ax = plt.subplots(figsize=(9.5, 5))
ax.bar(x - 1.5*w, acc, w, label="Accuracy", color="#1d4ed8")
ax.bar(x - 0.5*w, rec, w, label="Recall (Hosp)", color="#059669")
ax.bar(x + 0.5*w, f1h, w, label="F1 (Hosp)", color="#d97706")
ax.bar(x + 1.5*w, auc, w, label="AUC-ROC", color="#7c3aed")
ax.set_xticks(x)
ax.set_xticklabels(etiquetas, fontsize=8)
ax.set_ylim(0, 1.05)
ax.set_ylabel("Puntuación (0 a 1)")
ax.set_title("Evolución de Métricas por Cubo y Algoritmo (Test = 419,929 casos)")
ax.legend(ncol=4, loc="upper left")
ax.grid(axis="y", linestyle="--", alpha=0.4)
fig.tight_layout()
fig.savefig(EVID / "03_comparativa_cubos_ml.png")
plt.close(fig)

# --- Grafica 4: Matriz de Confusion del Mejor Modelo (Cubo 4 RF) ---
with open(RES / "matriz_confusion.csv", encoding="utf-8") as f:
    filas_cm = list(csv.DictReader(f))
mejor = filas_cm[-1]
cm = np.array([
    [int(mejor["tn_amb_ok"]), int(mejor["fp_falsa_alerta"])],
    [int(mejor["fn_hosp_perdido"]), int(mejor["tp_hosp_ok"])]
])

fig, ax = plt.subplots(figsize=(5.8, 4.8))
im = ax.imshow(cm, cmap="Blues")
ax.set_xticks([0, 1])
ax.set_yticks([0, 1])
ax.set_xticklabels(["Pred: Ambulatorio (0)", "Pred: Hospitalizado (1)"])
ax.set_yticklabels(["Real: Ambulatorio (0)", "Real: Hospitalizado (1)"])
tot = cm.sum()
for i in range(2):
    for j in range(2):
        pct = 100.0 * cm[i, j] / tot
        ax.text(j, i, f"{cm[i, j]:,}\n({pct:.2f}%)", ha="center", va="center",
                fontsize=10, fontweight="bold",
                color="white" if cm[i, j] > cm.max() * 0.5 else "black")
ax.set_title(f"Matriz de Confusión — {mejor['cubo']} ({mejor['algoritmo']})")
fig.tight_layout()
fig.savefig(EVID / "04_matriz_confusion_mejor_modelo.png")
plt.close(fig)

print("OK -> 4 graficas generadas en evidencias/")