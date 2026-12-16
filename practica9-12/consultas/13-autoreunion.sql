-- Autoreunión (SELF JOIN): ¿Qué pares de citas distintas comparten el mismo andén y el mismo proveedor?
SELECT c1.id_cita AS cita_a, c2.id_cita AS cita_b, c1.id_proveedor, c1.id_anden FROM cita c1 JOIN cita c2 ON c1.id_proveedor = c2.id_proveedor AND c1.id_anden = c2.id_anden AND c1.id_cita < c2.id_cita;
