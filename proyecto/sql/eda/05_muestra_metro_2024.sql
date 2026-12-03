-- 1. Control de cobertura de la afluencia diaria por línea del Metro.
SELECT
    unidad_operativa AS linea,
    MIN(fecha) AS primera_fecha,
    MAX(fecha) AS ultima_fecha,
    COUNT(*) AS filas,
    COUNT(DISTINCT fecha) AS fechas_distintas,
    COUNT(afluencia) AS dias_con_afluencia,
    COUNT(*) FILTER (WHERE afluencia IS NULL) AS dias_con_null
FROM proyecto.afluencia_diaria_historica
WHERE sistema = 'Metro'
  AND fecha >= DATE '2024-01-01'
  AND fecha < DATE '2025-01-01'
GROUP BY unidad_operativa
ORDER BY unidad_operativa;

-- 2. Muestra para el ranking de afluencia y los perfiles semanales.
SELECT
    fecha,
    unidad_operativa AS linea,
    afluencia
FROM proyecto.afluencia_diaria_historica
WHERE sistema = 'Metro'
  AND fecha >= DATE '2024-01-01'
  AND fecha < DATE '2025-01-01'
  AND afluencia IS NOT NULL
ORDER BY fecha, unidad_operativa;