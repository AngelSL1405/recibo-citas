-- Subconsulta en FROM: ¿Qué andenes atienden más citas que el promedio de citas por andén?
SELECT a.codigo, x.num_citas FROM anden a JOIN (SELECT id_anden, COUNT(*) AS num_citas FROM cita GROUP BY id_anden) x ON x.id_anden = a.id_anden WHERE x.num_citas > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM cita GROUP BY id_anden) s) ORDER BY x.num_citas DESC;
