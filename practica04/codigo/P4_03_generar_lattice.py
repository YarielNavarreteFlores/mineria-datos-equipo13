"""Equipo 13. Genera consultas PostgreSQL para la lattice de vigilancia."""
from pathlib import Path

# Cada eje define sus atributos de agrupación y la unión que los proporciona.
EJES = {
    "tipo_paciente": (["a.tipo_paciente"],
                      "LEFT JOIN p3_covid.dim_atencion_clinica a USING (id_atencion)"),
    "municipio": (["r.entidad_res", "r.municipio_res", "r.nombre_entidad", "r.nombre_municipio"],
                  "LEFT JOIN p3_covid.dim_residencia r USING (id_residencia)"),
    "mes": (["date_trunc('month', t.fecha)::date AS mes_ingreso"],
            "LEFT JOIN p3_covid.dim_fecha t ON t.id_fecha = f.id_fecha_ingreso"),
}


def subconjuntos(ejes, posicion=0, elegidos=()):
    """Cada llamada decide si el siguiente eje se omite o se incluye."""
    if posicion == len(ejes):
        yield elegidos
        return
    yield from subconjuntos(ejes, posicion + 1, elegidos)
    yield from subconjuntos(ejes, posicion + 1, elegidos + (ejes[posicion],))


def consulta(cubo):
    atributos = []
    uniones = []
    for eje in cubo:
        columnas, union = EJES[eje]
        atributos.extend(columnas)
        uniones.append(union)
    medidas = ["COUNT(*) AS registros", "COUNT(p.edad) AS registros_con_edad",
               "MIN(p.edad) AS edad_minima", "MAX(p.edad) AS edad_maxima",
               "ROUND(AVG(p.edad), 2) AS edad_promedio"]
    lineas = ["SELECT", "    " + ",\n    ".join(atributos + medidas),
              "FROM p3_covid.fact_registro_covid f",
              "LEFT JOIN p3_covid.dim_perfil_demografico p USING (id_perfil)", *uniones]
    if atributos:
        posiciones = ", ".join(str(i) for i in range(1, len(atributos) + 1))
        lineas.extend(["GROUP BY " + posiciones, "ORDER BY " + posiciones])
    return "\n".join(lineas) + ";\n"


def main():
    ejes = list(EJES)
    cubos = sorted(subconjuntos(ejes), key=lambda c: (len(c), c))
    assert len(cubos) == len(set(cubos)) == 2 ** len(ejes)
    carpeta = Path(__file__).resolve().parent / "sql_lattice"
    carpeta.mkdir(exist_ok=True)
    for cubo in cubos:
        nombre = "_".join(cubo) or "total"
        archivo = carpeta / f"{len(cubo)}D_{nombre}.sql"
        archivo.write_text(consulta(cubo), encoding="utf-8")
        print(archivo.name)
    print(f"Total: {len(cubos)} cubos")


if __name__ == "__main__":
    main()
