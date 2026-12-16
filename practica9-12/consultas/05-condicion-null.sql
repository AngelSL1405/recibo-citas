-- Manejo de NULL: ¿Qué operadores no tienen andén base asignado (IS NULL)?
SELECT o.id_usuario, u.nombre, o.id_anden_base FROM operador_anden o JOIN usuario u ON u.id_usuario = o.id_usuario WHERE o.id_anden_base IS NULL;
