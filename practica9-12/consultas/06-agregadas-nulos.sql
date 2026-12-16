-- Agregadas y NULL: ¿Cuántos operadores hay en total vs cuántos tienen andén base asignado?
SELECT COUNT(*) AS total_operadores, COUNT(id_anden_base) AS con_anden_base, COUNT(*) - COUNT(id_anden_base) AS sin_anden_base FROM operador_anden;
