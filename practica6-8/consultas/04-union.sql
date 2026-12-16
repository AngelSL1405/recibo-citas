-- Pregunta: ¿Qué usuarios son programadores de turno MATUTINO o tienen permiso de operador con montacargas?
-- Algebra:  π id_usuario (σ turno = 'MATUTINO' (programador_cita)) ∪ π id_usuario (σ cert_montacargas = true (operador_anden))
SELECT id_usuario FROM programador_cita WHERE turno = 'MATUTINO' UNION SELECT id_usuario FROM operador_anden WHERE cert_montacargas = TRUE ORDER BY id_usuario;
