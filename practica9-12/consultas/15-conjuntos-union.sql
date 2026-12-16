-- Conjuntos UNION: ¿Qué correos de contacto existen entre proveedores activos y usuarios internos?
SELECT correo, 'PROVEEDOR' AS origen FROM proveedor WHERE activo = TRUE UNION SELECT correo, 'USUARIO' AS origen FROM usuario ORDER BY origen, correo LIMIT 12;
