# Trabajo Individual (Prácticas 9–12) — Angel Ignacio Saavedra Lopez (`@AngelSL1405`)

**Grupo:** 3CV4 · **Proyecto:** `recibo-citas`

## 1. Tres consultas propias (incluyendo subconsulta correlacionada)

1. **Correlacionada (`EXISTS`) — Operadores que han descargado citas con rechazo de material:**
   - *TRC:* `{ o.id_usuario | operador_anden(o) and exists r (recepcion(r) and r.id_operador = o.id_usuario and exists rm (recepcion_material(rm) and rm.id_cita = r.id_cita and rm.cantidad_rechazada > 0)) }`
   - *SQL:*
     ```sql
     SELECT o.id_usuario, u.nombre
     FROM operador_anden o
     JOIN usuario u ON u.id_usuario = o.id_usuario
     WHERE EXISTS (
         SELECT 1 FROM recepcion r
         JOIN recepcion_material rm ON rm.id_cita = r.id_cita
         WHERE r.id_operador = o.id_usuario AND rm.cantidad_rechazada > 0
     );
     ```

2. **Ventana (`ROW_NUMBER`) — Última cita registrada por cada proveedor:**
   - *SQL:*
     ```sql
     WITH ultimas AS (
         SELECT id_proveedor, id_cita, fecha_programada, estado,
                ROW_NUMBER() OVER (PARTITION BY id_proveedor ORDER BY fecha_programada DESC, id_cita DESC) AS rn
         FROM cita
     )
     SELECT id_proveedor, id_cita, fecha_programada, estado FROM ultimas WHERE rn = 1;
     ```

3. **Agregación con `HAVING` — Andenes con promedio de duración de descarga superior a 50 minutos:**
   - *SQL:*
     ```sql
     SELECT a.codigo, ROUND(AVG(EXTRACT(EPOCH FROM (r.fin_descarga - r.inicio_descarga)) / 60.0), 1) AS prom_min
     FROM recepcion r
     JOIN cita c ON c.id_cita = r.id_cita
     JOIN anden a ON a.id_anden = c.id_anden
     GROUP BY a.codigo
     HAVING AVG(EXTRACT(EPOCH FROM (r.fin_descarga - r.inicio_descarga)) / 60.0) > 50;
     ```

## 2. Explicación propia de un disparador del equipo (`trg_cita_validar_proveedor_activo`)

El disparador `trg_cita_validar_proveedor_activo` se ejecuta `BEFORE INSERT OR UPDATE OF id_proveedor` por cada fila en `cita`. Antes de que PostgreSQL grabe la nueva cita en disco, consulta el valor booleano `activo` del proveedor referenciado en la tabla `proveedor`. Si `activo` es `FALSE`, aborta la sentencia con `RAISE EXCEPTION` antes de modificar índices o disparar la auditoría. Elegimos un disparador porque una clave foránea solo garantiza que el `id_proveedor` existe, y una restricción `CHECK` en PostgreSQL no puede consultar columnas de otra tabla; así la regla de negocio queda blindada sin importar si la inserción viene de Flask, de un script de carga o de `psql`.
