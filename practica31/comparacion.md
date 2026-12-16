# Comparación de Servicios de Hospedaje Estático

**Sitio publicado:** Página estática del proyecto `recibo-citas` (`docs/index.html`, estilos e imágenes EER/relacional).

## Tabla comparativa de los tres servicios

| Criterio | GitHub Pages | Netlify | Vercel |
|---|---|---|---|
| **Pasos solicitados** | Ir a *Settings → Pages*, elegir rama `main` y carpeta `/docs`, guardar. | Arrastrar carpeta `docs/` en Netlify Drop o conectar repo `AngelSL1405/recibo-citas` (directorio `docs`). | Iniciar sesión con GitHub, importar `AngelSL1405/recibo-citas`, definir *Root Directory* = `docs` y dar *Deploy*. |
| **Tiempo de despliegue** | ~45–60 segundos (workflow `pages-build-deployment`). | ~15–25 segundos. | ~20–30 segundos. |
| **Dirección otorgada** | `https://angelsl1405.github.io/recibo-citas/` | `https://gregarious-nougat-2bf1bb.netlify.app/` | `https://recibo-citas-docs-shtp.vercel.app` |
| **¿Incluye HTTPS?** | Sí, automático (TLS con Let's Encrypt). | Sí, automático. | Sí, automático. |
| **¿Se actualiza solo al hacer commit?** | Sí, con cada `git push` a `main`. | Sí (si se conecta al repositorio GitHub). | Sí, con despliegue automático y vistas previas por PR. |
| **Límites declarados (plan gratis)** | Repositorio recomendado <= 1 GB, 100 GB ancho de banda/mes, 10 builds/hora, solo contenido estático. | 100 GB ancho de banda/mes, 300 min de build/mes, funciones serverless limitadas. | 100 GB transferencia/mes, funciones serverless con límite de ejecución, uso no comercial en plan Hobby. |

## Elección cuando el proyecto necesite backend y base de datos

Ninguno de los tres servicios estáticos anteriores aloja de forma nativa un servidor Flask persistente con una base de datos PostgreSQL 16 tradicional sin rediseñar la aplicación a funciones *serverless*. Cuando `recibo-citas` requiera despliegue productivo permanente con backend y base de datos, **Vercel** (o **Netlify**) solo serviría para el frontend o APIs sin estado, por lo que elegiríamos complementar el frontend con un servicio PaaS orientado a contenedores como **Render** o **Railway** (o un **VPS** con Docker Compose), ya que permiten ejecutar directamente el mismo `app/app.py` (Flask) y el contenedor `postgres:16` con variables de entorno seguras y volúmenes persistentes, evitando reescribir el backend transaccional.
