# Investigación: Frontend, Backend y Servicios de Hospedaje

**Alumno:** Angel Ignacio Saavedra Lopez (`@AngelSL1405`) · **Boleta:** `2023630509` · **Grupo:** `3CV4`

## 1. Frontend y backend: responsabilidades, ejecución y lenguajes

En la arquitectura web moderna, una aplicación se divide en dos lados complementarios que se ejecutan en máquinas distintas y cumplen funciones bien delimitadas. El **frontend** (lado del cliente) constituye todo aquello con lo que la persona interactúa directamente: formularios, botones, tablas, validaciones inmediatas de interfaz y gráficos. Este código se descarga desde un servidor pero **se ejecuta físicamente en el navegador del dispositivo del usuario** (computadora o teléfono) utilizando tres tecnologías estándar: **HTML** para la estructura semántica, **CSS** para el diseño visual y **JavaScript** (o TypeScript con marcos como React o Vue) para la interactividad en tiempo real (MDN Web Docs, 2024).

El **backend** (lado del servidor), en cambio, **se ejecuta en un servidor remoto o contenedor** al que el usuario final no tiene acceso directo. Ahí residen las reglas críticas del negocio, la autenticación de cuentas, el control de permisos y la comunicación con el sistema gestor de bases de datos. En sistemas cotidianos como la banca en línea o una tienda electrónica, el navegador dibuja el carrito de compras (frontend), pero es el backend quien verifica el saldo real, descuenta inventario dentro de una transacción y guarda el pedido en PostgreSQL. Los lenguajes más usados en backend incluyen **Python** (Flask, FastAPI, Django), **JavaScript/TypeScript** (Node.js), **Java** (Spring Boot), **Go** y **C#** (.NET) (Kurose & Ross, 2021).

## 2. Qué ocurre paso a paso desde que escribes una dirección hasta ver la página

Cuando una persona teclea `https://angelsl1405.github.io/recibo-citas/` en su navegador y presiona Enter, se desencadena una cadena coordinada de protocolos de red (Kurose & Ross, 2021):

1. **Resolución DNS:** El navegador consulta al Sistema de Nombres de Dominio (DNS) para traducir el nombre legible `angelsl1405.github.io` en la dirección IP numérica del servidor de GitHub Pages.
2. **Conexión TCP y negociación TLS (HTTPS):** El navegador abre una conexión TCP hacia el puerto 443 del servidor y realiza el *handshake* TLS, verificando el certificado digital del sitio y acordando claves simétricas para cifrar el tráfico.
3. **Petición HTTP:** El navegador envía una solicitud `GET /recibo-citas/ HTTP/2` indicando encabezados como el idioma preferido y formatos aceptados.
4. **Respuesta del servidor:** El servidor localiza el archivo `docs/index.html` y responde con código `200 OK` y el documento HTML.
5. **Análisis, recursos y renderizado:** El navegador construye el DOM a partir del HTML, solicita los archivos vinculados (hojas CSS, imágenes como `modelo_eer.png` y scripts JS) usando rutas relativas, construye el árbol de renderizado y pinta la página final en pantalla.

## 3. API y por qué una página estática no puede conectarse directo a una base de datos

Una **Interfaz de Programación de Aplicaciones (API)** —frecuentemente diseñada bajo el estilo arquitectónico REST sobre HTTP con mensajes JSON— es el contrato formal de rutas y métodos (`GET`, `POST`, `PATCH`, `DELETE`) mediante el cual el frontend solicita datos o acciones al backend sin conocer cómo están almacenados internamente (Fielding, 2000). Por ejemplo, en un sistema escolar o en `recibo-citas`, el navegador envía `POST /api/citas` con un JSON, y el backend valida los datos antes de ejecutar el `INSERT` en PostgreSQL.

Una **página estática no puede ni debe conectarse directamente a una base de datos** por dos razones fundamentales: primero, técnicas —los navegadores solo hablan HTTP/WebSockets y no hablan el protocolo binario TCP nativo de PostgreSQL o MySQL—; segundo, de seguridad crítica —todo código JavaScript servido al navegador es visible para cualquier visitante, por lo que incluir credenciales de base de datos en el frontend expondría el usuario y contraseña a todo Internet, permitiendo borrar o robar todas las tablas en segundos—.

## 4. Servicios de hospedaje: estático, con servidor de aplicaciones, compartido, VPS y nube

Un **servicio de hospedaje (hosting)** provee el almacenamiento, el poder de cómputo y la conectividad permanente a Internet necesarios para que un sitio sea accesible públicamente. Un **hospedaje estático** (como GitHub Pages o Netlify) únicamente entrega archivos preconstruidos (HTML, CSS, JS, imágenes) desde una red de distribución de contenido (CDN), sin ejecutar procesos persistentes de Python ni mantener una base de datos relacional viva. En contraste, un **hospedaje con servidor de aplicaciones** (como Render, Railway o Fly.io) ejecuta procesos backend en tiempo real, soporta variables de entorno secretas y se enlaza con bases de datos gestionadas.

En cuanto a los modelos de infraestructura: el **hospedaje compartido** aloja decenas de sitios de distintos clientes sobre un mismo servidor físico y sistema operativo (económico pero con recursos y configuración muy limitados); un **Servidor Virtual Privado (VPS)** asigna una máquina virtual aislada con acceso administrador (`root`), CPU y RAM dedicados donde el desarrollador instala Docker y PostgreSQL a la medida; y la **nube (Cloud)** ofrece infraestructura elástica bajo demanda (cómputo sin servidor, contenedores gestionados, bases de datos distribuidas y balanceadores globales) que escala automáticamente y se cobra por uso real (Armbrust et al., 2010).

## 5. Dominio, DNS y titularidad del dominio publicado

Un **nombre de dominio** es el identificador jerárquico legible por humanos que sustituye direcciones IP difíciles de recordar (por ejemplo, `ipn.mx` o `github.io`). El **Sistema de Nombres de Dominio (DNS)** funciona como una base de datos distribuida y jerárquica en caché que traduce esos nombres en direcciones IP y otros registros (`A`, `AAAA`, `CNAME`, `TXT`). En el caso de nuestra publicación en `https://angelsl1405.github.io/recibo-citas/`, **el dominio raíz `github.io` pertenece a GitHub, Inc. (subsidiaria de Microsoft)**, quien nos concede el subdominio gratuito `angelsl1405.github.io` mientras mantengamos el repositorio publicado; no somos propietarios del dominio, aunque podríamos apuntar un dominio propio comprado en un registrador mediante registros `CNAME`.

## 6. HTTPS y límites habituales de los planes gratuitos

**HTTPS** (*Hypertext Transfer Protocol Secure*) combina HTTP con el protocolo criptográfico **TLS** (*Transport Layer Security*), garantizando tres propiedades en cada intercambio: **confidencialidad** (cifrado de extremo a extremo para que nadie en una red Wi-Fi pública lea contraseñas o formularios), **integridad** (impide alterar respuestas en tránsito) y **autenticidad** (certificados emitidos por autoridades certificadoras verifican que el servidor es legítimo).

Los **planes gratuitos** de hospedaje estático y en la nube suelen incluir HTTPS automático (vía Let's Encrypt), pero imponen límites claros: ancho de banda mensual acotado (p. ej., 100 GB/mes en GitHub Pages o Netlify), tamaño máximo de repositorio o despliegue (1 GB en GitHub Pages), prohibición de uso comercial intensivo, y en servicios con backend gratuito, suspensión automática (*spin-down*) tras minutos de inactividad y límites de filas o almacenamiento en bases de datos.

## Referencias (APA 7.ª edición)

- Armbrust, M., Fox, A., Griffith, R., Joseph, A. D., Katz, R., Konwinski, A., Lee, G., Patterson, D., Rabkin, A., Stoica, I., & Zaharia, M. (2010). A view of cloud computing. *Communications of the ACM*, 53(4), 50–58. https://doi.org/10.1145/1721654.1721661
- Fielding, R. T. (2000). *Architectural styles and the design of network-based software architectures* [Tesis doctoral, University of California, Irvine].
- Kurose, J. F., & Ross, K. W. (2021). *Computer networking: A top-down approach* (8.ª ed.). Pearson.
- MDN Web Docs. (2024). *How the web works*. Mozilla Foundation. https://developer.mozilla.org/en-US/docs/Learn/Getting_started_with_the_web/How_the_web_works
