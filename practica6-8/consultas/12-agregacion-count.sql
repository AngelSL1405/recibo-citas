-- Pregunta: ¿Cuántas citas tiene cada estado operativo?
-- Algebra:  γ estado; COUNT(id_cita)→total_citas (cita)
SELECT estado, COUNT(id_cita) AS total_citas FROM cita GROUP BY estado ORDER BY total_citas DESC;
