-- Condición BETWEEN e IN: ¿Qué citas entre 2026-11-01 y 2026-11-08 están PROGRAMADA o EN_ANDEN?
SELECT id_cita, fecha_programada, estado FROM cita WHERE fecha_programada BETWEEN DATE '2026-11-01' AND DATE '2026-11-08' AND estado IN ('PROGRAMADA', 'EN_ANDEN') ORDER BY fecha_programada;
