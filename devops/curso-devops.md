# DevOps desde cero hasta una arquitectura real

> **Formaciones Fran** · Ruta práctica de Linux, redes, HTTP, Docker, proxies, acceso remoto seguro, CI/CD y operaciones.
>
> **Duración orientativa:** 48 horas · **Ritmo sugerido:** 8–10 semanas · **Nivel:** inicial–intermedio · **Última revisión:** 17 de noviembre de 2026.

## Objetivo

Aprender a **entender, diseñar, desplegar, diagnosticar y mantener** la infraestructura de aplicaciones modernas sin tratar las herramientas como cajas negras. El hilo conductor es un laboratorio incremental que culmina en una arquitectura semejante a una instalación empresarial de OpenClaw con agentes, gateways e integraciones MCP/Odoo. **El laboratorio es independiente de cualquier sistema de producción.**

Al finalizar deberías poder:

- Describir el recorrido de una petición desde el navegador hasta una aplicación en un contenedor.
- Diferenciar máquina, proceso, servicio, puerto, contenedor, proxy, túnel y plataforma de identidad.
- Inspeccionar Linux y diagnosticar fallos de conectividad básicos.
- Desplegar aplicaciones con Docker Compose, redes internas y almacenamiento persistente.
- Elegir cuándo necesitas Nginx, Caddy, Tailscale, Cloudflare Tunnel y Cloudflare Access.
- Validar configuraciones en GitHub Actions y preparar cambios reversibles.
- Identificar riesgos de seguridad y establecer un mínimo de logs, backups y recuperación.

**Alcance realista:** 48 horas permiten obtener una base operativa y autonomía para problemas habituales, pero no equivalen a experiencia profesional avanzada en seguridad, redes o SRE.

## Método y normas del laboratorio

- **30 % conceptos, 50 % práctica, 20 % diagnóstico y evaluación.**
- Cada módulo incluye teoría, observación, un laboratorio, comprobación y recursos externos.
- Trabaja en una máquina o VM **de pruebas**, idealmente Ubuntu; no uses los gateways ni los datos reales de GrupRead.
- Prioriza servicios ligados a `127.0.0.1` para evitar exposiciones accidentales.
- No pegues claves, contraseñas, tokens, secretos, configuraciones privadas ni datos corporativos en este repositorio **público**.
- Los ejemplos presuponen Ubuntu, Python 3 y, desde el módulo 4, Docker + Compose ya instalados. La instalación y permisos de Docker deben revisarse por separado.
- Los ejemplos que consultan Internet se hacen contra recursos públicos de demostración. Para acceso remoto, prepara una identidad y un entorno de pruebas independientes.
- Cuando haya cambios de infraestructura, anota siempre cómo **revertirlos**.

## Itinerario de 48 horas

| Módulo | Tema | Horas | Entregable |
|:--|:--|--:|:--|
| 0 | El mapa de una arquitectura informática | 2 | Diagrama y glosario propio |
| 1 | Linux, procesos, servicios y sistema operativo | 4 | Servidor local y diagnóstico de procesos |
| 2 | Redes, IP, puertos, DNS y conectividad | 6 | Mapa de red y lista de comprobaciones |
| 3 | HTTP, HTTPS, TLS y comunicación web | 5 | Análisis de una petición HTTP/HTTPS |
| 4 | Docker, contenedores, redes y volúmenes | 6 | Contenedor y Compose reproducibles |
| 5 | Servidores web, Nginx y Caddy | 5 | Proxy inverso a un servicio interno |
| 6 | Tailscale, Cloudflare Tunnel, Access y SSO | 5 | Diseño y prueba de acceso protegido |
| 7 | Git, GitHub Actions y CI/CD | 5 | Validación de configuración en CI |
| 8 | Seguridad, logs, backups y observabilidad | 4 | Simulación de incidente y recuperación |
| 9 | Proyecto final integrado | 6 | Infraestructura documentada y demostrable |
| | **Total** | **48** | |

## Mapa mental general

```mermaid
flowchart TD
    U[Usuario: PC o móvil] --> DNS[DNS: nombre a dirección]
    DNS --> NET[Conectividad y protocolos]
    NET --> ACCESS[Control de acceso: identidad y permisos]
    ACCESS --> ROUTE[Enrutamiento: túnel o proxy, según diseño]
    ROUTE --> HOST[Host Linux]
    HOST --> CONT[Docker / contenedores, si se usan]
    CONT --> APP[Aplicación: OpenClaw, servicio web...]
    APP --> API[APIs, MCP, Odoo, bases de datos]
```

Este es un **esquema conceptual**, no una receta rígida. No todos los despliegues necesitan simultáneamente Cloudflare, Tailscale, Nginx, Caddy y Docker.

---

## Módulo 0. Entender la arquitectura antes que las herramientas — 2 h

### Conceptos

| Concepto | Definición operativa |
|:--|:--|
| Máquina física | Ordenador con CPU, RAM, disco y red. |
| Servidor | Equipo o programa que proporciona un servicio. |
| Proceso | Instancia de un programa en ejecución. |
| Servicio | Programa administrado para proporcionar una función de manera continuada. |
| API | Interfaz de comunicación entre programas. |
| Gateway | Componente que actúa como entrada o coordinador de comunicaciones. |
| Proxy inverso | Intermediario que recibe peticiones de clientes y las envía a servidores internos. |
| Contenedor | Uno o varios procesos con aislamiento y configuración de recursos específica. |
| Túnel | Canal de comunicación establecido entre extremos/redes para transportar tráfico. |
| DevOps | Prácticas que integran desarrollo, entrega y operación mediante colaboración y automatización. |

### Preguntas guía

1. Si tu aplicación se ejecuta en un PC apagado, ¿qué deja de responder? ¿Por qué?
2. ¿Es lo mismo una aplicación instalada que una aplicación ejecutándose?
3. ¿Qué diferencia hay entre publicar un servicio e identificar/autenticar a quien entra?
4. ¿Por qué un proxy y un túnel pueden colaborar, aunque no siempre se necesiten los dos?

### Entregable

Dibuja en papel o Mermaid: **móvil → red → entrada → máquina → proceso → servicio externo**. Anota la responsabilidad de cada paso, sin utilizar nombres comerciales.

**Lectura:** [MDN — Cómo funciona la web](https://developer.mozilla.org/es/docs/Learn_web_development/Getting_started/Web_standards/How_the_web_works).

**Criterio de superación:** explicar con tus palabras cada elemento y por qué existe.

---

## Módulo 1. Linux: qué pasa dentro de un servidor — 4 h

### Aprenderás

- Diferencias entre kernel, distribución, terminal y shell.
- Árbol de directorios, permisos, usuarios y grupos.
- Procesos, señales, puertos de escucha y servicios `systemd`.
- Archivos de configuración y registros (`journalctl`).
- Diferencia entre instalar, arrancar y mantener un servicio.

### Laboratorio 1: levantar un servidor HTTP en Ubuntu

En una terminal:

```bash
mkdir -p ~/devops-lab/mi-web
cd ~/devops-lab/mi-web
echo '<h1>Mi primer servidor</h1>' > index.html
python3 -m http.server 8765 --bind 127.0.0.1
```

En el navegador del **mismo equipo**, abre `http://127.0.0.1:8765`. En una segunda terminal ejecuta:

```bash
curl -I http://127.0.0.1:8765
ss -lntp | grep 8765
ps aux | grep '[h]ttp.server'
```

Ahora vuelve a la primera terminal y pulsa `Ctrl+C`. Repite `curl` y explica por qué falla.

### Comprobaciones

- ¿Cuál es el **PID** del servidor y qué significa?
- ¿Qué hace `--bind 127.0.0.1`?
- ¿Qué ha cambiado al pulsar `Ctrl+C`? ¿Se ha desinstalado Python?
- ¿Qué necesitarías para mantener una aplicación arrancada automáticamente tras reiniciar el sistema?

### Recursos

- [Linux Foundation — Introduction to Linux (LFS101)](https://training.linuxfoundation.org/training/introduction-to-linux/). Curso introductorio; revisa el idioma y las condiciones de acceso actuales.
- [MIT — The Missing Semester](https://missing.csail.mit.edu/). Herramientas de terminal, entorno de desarrollo, debugging y automatización.
- [Ubuntu — Documentación oficial](https://documentation.ubuntu.com/).

**Criterio de superación:** encontrar un proceso, identificar dónde escucha y detenerlo sin confundirlo con una desinstalación.

---

## Módulo 2. Redes: IP, puertos, DNS y conectividad — 6 h

### Aprenderás

- Direcciones IPv4 públicas, privadas y de loopback; máscaras y subredes a nivel introductorio.
- Redes LAN, Internet, router, puerta de enlace, NAT y firewall.
- Conexiones TCP, datagramas UDP, puertos origen/destino.
- Resolución DNS: registros A, AAAA y CNAME; caché y propagación.
- Diferencia entre `127.0.0.1`, la IP de tu equipo en la LAN y `0.0.0.0` usado como dirección de escucha.
- Por qué `localhost` dentro de un contenedor se refiere al propio contenedor.

| Dirección de ejemplo | Significado |
|:--|:--|
| `127.0.0.1` | Loopback: el propio equipo o espacio de red donde se ejecuta el proceso. |
| `192.168.1.50` | Dirección privada de ejemplo para una LAN. |
| `0.0.0.0` | En una configuración de escucha IPv4: todas las interfaces disponibles. |

### Laboratorio 2: inspeccionar una red

```bash
ip -br addr
ip route
getent hosts developer.mozilla.org
ss -lnt
```

1. Identifica tu interfaz de red y tu dirección privada.
2. Encuentra la ruta predeterminada.
3. Explica la función de `getent hosts`.
4. Repite el servidor del módulo 1: ¿es accesible desde otro dispositivo de tu LAN? ¿Por qué no debería serlo cuando se enlaza a loopback?
5. No abras puertos del router durante este laboratorio.

### Diagnóstico guiado

Ante «no puedo entrar a la web», revisa en orden:

1. ¿Está encendido el host?
2. ¿Se resuelve el nombre DNS a la dirección esperada?
3. ¿Existe conectividad de red?
4. ¿Está escuchando el programa en el puerto y la interfaz adecuados?
5. ¿El firewall o las reglas de red permiten el flujo?
6. ¿El servicio responde, pero devuelve un error de aplicación?

### Recursos

- [Cisco Networking Academy — Networking Basics](https://www.netacad.com/courses/networking-basics). Curso didáctico; la oferta/idioma pueden variar.
- [Cloudflare Learning Center — ¿Qué es DNS?](https://www.cloudflare.com/learning/dns/what-is-dns/).
- [Cloudflare Learning Center — ¿Qué es un firewall?](https://www.cloudflare.com/learning/security/what-is-a-firewall/).

**Criterio de superación:** explicar una incidencia indicando si el fallo probablemente está en DNS, red, puerto, firewall o aplicación, sin modificar todo a la vez.

---

## Módulo 3. HTTP, HTTPS y TLS — 5 h

### Aprenderás

- Modelo petición/respuesta de HTTP y semántica de métodos: GET, POST, PUT, PATCH, DELETE.
- URL, hostname, ruta, query, cabeceras, cuerpo y cookies.
- Códigos de respuesta; distinción entre errores de cliente y de servidor.
- TLS, certificados, confianza, caducidad y terminación TLS.
- Autenticación, autorización y sesión: no son sinónimos de HTTPS.
- Cuándo intervienen WebSockets en aplicaciones interactivas.

| Código | Interpretación habitual |
|:--|:--|
| 200 | Petición satisfactoria. |
| 301 | Redirección permanente. |
| 401 | Se requiere autenticación o credenciales válidas. |
| 403 | Acceso prohibido. |
| 404 | Recurso inexistente. |
| 502 | El gateway/proxy recibió una respuesta inválida de otro servidor. |
| 503 | Servicio temporalmente no disponible. |

### Laboratorio 3: observar una petición

```bash
curl -I https://developer.mozilla.org
curl -v https://example.com
```

En Chrome/Firefox abre **Herramientas para desarrolladores → Red/Network** y recarga una página de pruebas. Identifica el dominio, la ruta solicitada, el método, las cabeceras, el código de estado y si la comunicación usa HTTPS.

### Caso de diagnóstico

Un usuario llega al login pero al entrar recibe `403`. ¿Es posible que DNS y HTTPS estén funcionando perfectamente? **Sí**: la infraestructura puede ser alcanzable y estar cifrada mientras que la aplicación deniega permisos.

### Recursos

- [MDN — Visión general de HTTP](https://developer.mozilla.org/es/docs/Web/HTTP/Overview).
- [MDN — Códigos de estado HTTP](https://developer.mozilla.org/es/docs/Web/HTTP/Status).
- [Cloudflare — ¿Qué es SSL/TLS?](https://www.cloudflare.com/learning/ssl/what-is-ssl/).

**Criterio de superación:** seguir una petición con el inspector y distinguir errores del protocolo, del proxy y de la aplicación.

---

## Módulo 4. Docker: empaquetar y ejecutar servicios — 6 h

### Aprenderás

| Elemento | Descripción |
|:--|:--|
| Imagen | Plantilla para crear contenedores. |
| Contenedor | Instancia de ejecución de una imagen. |
| Dockerfile | Declaración de cómo construir una imagen. |
| Volumen | Mecanismo de persistencia de datos. |
| Red Docker | Conectividad entre contenedores. |
| Docker Compose | Configuración declarativa de varios servicios mediante YAML. |

### Prerrequisito

Docker Engine y Docker Compose deben estar instalados en un equipo **de laboratorio**. Verifica:

```bash
docker --version
docker compose version
```

> **Seguridad:** pertenecer al grupo `docker` otorga privilegios muy elevados sobre el host. No añadas usuarios a ese grupo sin entender sus implicaciones.

### Laboratorio 4: Nginx como contenedor

```bash
docker run --rm \
  --name devops-web \
  -p 127.0.0.1:8080:80 \
  nginx:alpine
```

Desde el navegador local, abre `http://127.0.0.1:8080`. En otra terminal:

```bash
docker ps
docker logs devops-web
docker inspect devops-web
```

Interrumpe el comando con `Ctrl+C` y comprueba que el contenedor desaparece por `--rm`.

### Ejercicios de comprensión

- ¿Por qué el puerto **8080 del host** puede conectar con el **80 del contenedor**?
- ¿Por qué no hemos publicado el puerto en `0.0.0.0`?
- ¿Cuándo necesitas un volumen? ¿Qué ocurre si guardas información únicamente dentro del sistema de archivos efímero de un contenedor?
- ¿Qué ventajas tiene declarar tus servicios en un archivo versionado, en lugar de repetir comandos manuales?

### Recursos

- [Docker — Get Started](https://docs.docker.com/get-started/).
- [Docker Compose — Getting Started](https://docs.docker.com/compose/gettingstarted/).
- [Docker Engine — Post-installation steps for Linux](https://docs.docker.com/engine/install/linux-postinstall/) (revisar notas de seguridad).

**Criterio de superación:** recrear un servicio desde una imagen y explicar redes, puertos, logs y persistencia.

---

## Módulo 5. Nginx, Caddy y proxies inversos — 5 h

### Aprenderás

- Diferencia entre servidor web, proxy directo y proxy inverso.
- Proxy inverso como punto de entrada a varios servicios.
- Enrutamiento por hostname, ruta o puerto.
- Cabeceras, IP de cliente, WebSockets, TLS y confianza entre proxies.
- Diferencias entre Nginx (control y flexibilidad) y Caddy (configuración y HTTPS simplificados).
- Cómo decidir si realmente necesitas un proxy cuando un túnel ya sabe enrutar.

### Laboratorio 5: dos contenedores y un proxy

Crea una carpeta de pruebas:

```bash
mkdir -p ~/devops-lab/proxy
cd ~/devops-lab/proxy
```

Archivo `compose.yaml`:

```yaml
services:
  web:
    image: nginx:alpine

  proxy:
    image: caddy:2
    ports:
      - "127.0.0.1:8080:8080"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
    depends_on:
      - web
```

Archivo `Caddyfile`:

```caddyfile
:8080 {
    reverse_proxy web:80
}
```

Arranque y verificación:

```bash
docker compose config -q
docker compose up -d
curl -I http://127.0.0.1:8080
docker compose ps
docker compose logs --tail=30
```

Limpieza:

```bash
docker compose down
```

**Qué acaba de ocurrir:** el navegador o `curl` conecta con Caddy en el puerto 8080 del host; Caddy contacta con `web:80` por la red interna de Compose; `web` no necesita publicar un puerto en el host.

> Este ejemplo usa **HTTP local** deliberadamente. El HTTPS automático de Caddy con certificados públicos requiere un nombre de dominio y cumplir los requisitos de DNS, validación y conectividad correspondientes.

### Diagnóstico

- ¿Qué falla si detienes el contenedor `web` pero dejas `proxy` activo?
- ¿Qué cambia si escribes `reverse_proxy localhost:80` dentro del contenedor `proxy`? ¿A qué `localhost` hace referencia?
- ¿Cuál es la diferencia entre un error del proxy y una respuesta `403` de la aplicación?

### Recursos

- [Caddy — Reverse proxy quick-start](https://caddyserver.com/docs/quick-starts/reverse-proxy).
- [Caddy — HTTPS quick-start](https://caddyserver.com/docs/quick-starts/https).
- [NGINX — Configuring a reverse proxy](https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy/).

**Criterio de superación:** dibujar y demostrar el recorrido de una petición pasando por dos contenedores, y justificar si un proxy es necesario.

---

## Módulo 6. Tailscale, Cloudflare Tunnel, Access y SSO — 5 h

### Aprenderás

| Problema | Solución de ejemplo | Precisión importante |
|:--|:--|:--|
| Conectar dispositivos privados | Tailscale | Acceso por una red privada controlada por políticas. |
| Hacer accesible un servicio interno mediante Cloudflare | Cloudflare Tunnel | `cloudflared` inicia conexiones salientes; no equivale por sí solo a autorización de usuarios. |
| Identificar usuarios y aplicar políticas de acceso | Cloudflare Access | Puede exigir identidad y reglas, pero la aplicación debe mantener su propio control de permisos. |
| Ofrecer una entrada HTTP a diferentes aplicaciones | Caddy/Nginx u otras rutas | No es obligatorio añadir una capa de proxy en todos los diseños. |

### Laboratorio 6: acceso privado y comparación de alternativas

1. Monta una aplicación de pruebas que solo escuche en loopback.
2. Estudia Tailscale Serve para acceder desde **otro dispositivo autorizado de tu tailnet**.
3. Verifica que un dispositivo no autorizado no obtiene acceso.
4. Dibuja una alternativa con Cloudflare Tunnel + Access, incluyendo el proveedor de identidad, las políticas y la autenticación de la aplicación.
5. Compara ventajas, costes, superficie de exposición y dependencias operativas.

No conectes los gateways empresariales ni publiques un panel administrativo real como parte del ejercicio.

### Recursos

- [Tailscale — Serve](https://tailscale.com/docs/features/tailscale-serve).
- [Tailscale — Ejemplos de Serve](https://tailscale.com/docs/reference/examples/serve).
- [Cloudflare Tunnel — Documentación](https://developers.cloudflare.com/tunnel/).
- [Cloudflare — Crear un túnel local](https://developers.cloudflare.com/tunnel/features/locally-managed-tunnels/create-local-tunnel/).
- [Cloudflare Access — Documentación](https://developers.cloudflare.com/cloudflare-one/identity/).

**Criterio de superación:** explicar por qué «tener túnel», «tener HTTPS» y «tener autorización» son propiedades distintas.

---

## Módulo 7. GitHub Actions, CI/CD y despliegues — 5 h

### Aprenderás

- Git, ramas, commits y revisiones.
- Integración continua (CI) frente a despliegue o entrega continua (CD).
- Workflows, jobs, steps, runners, secretos y artefactos de GitHub Actions.
- Validaciones automáticas, etiquetas de versiones, rollback y configuración como código.
- Separación de entornos de desarrollo, pruebas y producción.

### Laboratorio 7: validar Docker Compose automáticamente

Crea un repositorio **de prácticas** con `compose.yaml` del módulo 5 y añade `.github/workflows/validar.yml`:

```yaml
name: Validar infraestructura

on:
  push:
  pull_request:

jobs:
  validar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Validar Docker Compose
        run: docker compose config -q
```

Haz un commit con YAML válido y verifica la ejecución. Después realiza un cambio de prueba que rompa la sintaxis, observa el error y revierte el cambio.

> Este workflow verifica **sintaxis y consistencia básica** del Compose. No demuestra que las aplicaciones funcionen ni que sean seguras. Para producción conviene fijar versiones de acciones y ampliar las pruebas.

### Recursos

- [GitHub Actions — Quickstart](https://docs.github.com/en/actions/writing-workflows/quickstart).
- [GitHub Skills](https://skills.github.com/).
- [GitHub Docs — Revisión de código y pull requests](https://docs.github.com/en/pull-requests).

**Criterio de superación:** provocar deliberadamente un fallo de CI, leer su causa y recuperar una versión válida.

---

## Módulo 8. Seguridad, observabilidad, backups y recuperación — 4 h

### Aprenderás

- Principio de mínimo privilegio, gestión de identidades y separación de roles.
- Riesgos de credenciales, secretos en repositorios y permisos excesivos de Docker.
- Logs, métricas, chequeos de salud y alertas útiles.
- Diferencia entre copia de seguridad y **restauración probada**.
- Puntos de recuperación y procedimientos reversibles de despliegue.
- Diagnóstico por capas: DNS → red → proxy → proceso → aplicación → dependencias.

### Laboratorio 8: incidente controlado

1. Levanta el laboratorio del módulo 5.
2. Detén el backend (`docker compose stop web`).
3. Comprueba el resultado de `curl` y los logs del proxy.
4. Formula una hipótesis de la causa del fallo **antes** de corregirla.
5. Recupera el backend (`docker compose start web`).
6. Repite la petición y comprueba la recuperación.
7. Escribe un informe breve: síntoma, impacto, causa, comprobaciones, solución y prevención.

### Recursos

- [OWASP Top 10](https://owasp.org/Top10/).
- [Google SRE Book — Monitoring Distributed Systems](https://sre.google/sre-book/monitoring-distributed-systems/).
- [Docker — Logs](https://docs.docker.com/reference/cli/docker/container/logs/).

**Criterio de superación:** localizar un fallo por evidencias, restaurar el servicio y describir cómo evitarlo o detectarlo antes.

---

## Módulo 9. Proyecto final integrado — 6 h

### Objetivo

Construir en local una maqueta de infraestructura que sirva como base conceptual para analizar una arquitectura de OpenClaw con dos gateways y usuarios de distintos perfiles, **sin utilizar credenciales ni servicios reales de GrupRead**.

```mermaid
flowchart TD
    U[PC / smartphone autorizado] --> Z[Acceso protegido: Tailscale o Cloudflare Access + Tunnel]
    Z --> P[Entrada: enrutamiento del túnel o proxy]
    subgraph L[Host Linux de laboratorio]
       P --> A[Servicio A]
       P --> B[Servicio B]
       A --> M[API simulada]
    end
    CI[GitHub Actions: validación] -.-> L
    LOG[Logs y verificación] -.-> A
    LOG -.-> B
```

### Lista de competencias

- [ ] Levantar dos servicios aislados con Docker Compose.
- [ ] Identificar qué puertos están publicados y cuáles son internos.
- [ ] Configurar un proxy inverso, o justificar por qué no hace falta.
- [ ] Establecer un acceso remoto privado o sujeto a identidad (solo en la maqueta).
- [ ] Validar cambios de configuración mediante GitHub Actions.
- [ ] Diagnosticar una avería simulada utilizando observaciones y logs.
- [ ] Restaurar el servicio y documentar el procedimiento.
- [ ] Dibujar el recorrido completo de una petición y los límites de confianza.

### Memoria final a entregar

1. **Diagrama:** componentes, dirección de tráfico y límites de confianza.
2. **Inventario:** servicios, puertos internos/externos, redes, volúmenes.
3. **Decisiones:** por qué eliges o descartas Caddy, Nginx, Tailscale y Cloudflare.
4. **Seguridad:** autenticación, autorización, secretos y políticas.
5. **Operación:** cómo comprobar salud, consultar logs, actualizar y revertir.
6. **Prueba de fallo:** evidencia del problema, resolución y aprendizaje.
7. **Adaptación a OpenClaw:** qué debería verificarse antes de trasladar la arquitectura a gateways reales.

### Adaptación a OpenClaw: precauciones

OpenClaw puede utilizar sesiones, canales, agentes y mecanismos propios de autenticación y autorización. **No se debe asumir que proteger el acceso con Cloudflare Access resuelve automáticamente la separación entre usuarios y agentes.** Se deben contrastar versión, configuración del gateway, cabeceras de proxy confiables, emparejamiento de dispositivos y límites de confianza.

Referencia principal: [Repositorio oficial de OpenClaw](https://github.com/openclaw/openclaw), especialmente [su documentación](https://github.com/openclaw/openclaw/tree/main/docs) y la [documentación del gateway](https://docs.openclaw.ai/gateway/configuration).

---

## Evaluación inicial (5 preguntas)

Intenta responder antes de consultar las soluciones.

1. Una aplicación escucha en `127.0.0.1:3000`. ¿Puede entrar directamente otro ordenador de la red?
   - A. Sí, si conoce la IP.
   - B. No; solo escucha en loopback.
   - C. Sí, si ambos usan Linux.
2. ¿Qué hace principalmente Docker Compose?
   - A. Cifra el tráfico HTTPS.
   - B. Define y administra servicios relacionados.
   - C. Sustituye Linux.
3. Si ya utilizas Cloudflare Tunnel, ¿necesitas obligatoriamente Nginx?
   - A. Sí.
   - B. No, depende del enrutamiento necesario.
   - C. Sí, para generar contraseñas.
4. ¿Qué diferencia existe entre autenticación y autorización?
   - A. Ninguna.
   - B. La primera verifica identidad; la segunda determina permisos.
   - C. La autenticación es exclusiva de Docker.
5. Un contenedor arranca y se detiene inmediatamente. ¿Qué inspeccionas primero?
   - A. Estado y logs del contenedor.
   - B. DNS público.
   - C. Certificado del navegador.

<details>
<summary>Ver soluciones razonadas</summary>

1. **B.** El proceso solo escucha en loopback del entorno donde se ejecuta.
2. **B.** Compose declara servicios, redes, volúmenes y opciones de ejecución.
3. **B.** Cloudflare Tunnel puede dirigir tráfico a un servicio sin proxy adicional.
4. **B.** Un usuario puede identificarse correctamente y carecer de autorización.
5. **A.** El estado y los logs del proceso suelen ofrecer el primer diagnóstico útil.

</details>

## Cómo distribuir las sesiones

| Semana sugerida | Trabajo |
|:--|:--|
| 1 | Módulos 0–1; primer servicio Linux. |
| 2 | Módulo 2, parte 1: IP, interfaces, rutas. |
| 3 | Módulo 2, parte 2: DNS, puertos, diagnóstico. |
| 4 | Módulo 3: HTTP/HTTPS y herramientas del navegador. |
| 5 | Módulo 4: Docker y Compose. |
| 6 | Módulo 5: proxies y balance de necesidad/complejidad. |
| 7 | Módulo 6: acceso remoto protegido. |
| 8 | Módulo 7: GitHub Actions y CI. |
| 9 | Módulo 8: recuperación y seguridad. |
| 10 | Módulo 9: proyecto integrado y memoria final. |

Los tiempos son orientativos: avanza según **competencias demostradas**, no simplemente por horas consumidas.

## Ampliación opcional de Linux

Para seguir el itinerario completo, abre el [curso de Administración de Linux](../linux/README.md), con 17 capítulos, laboratorios y proyecto final.

[Administración de Linux con un servicio de prueba](administracion-linux.md) reúne lecturas para cada módulo y tres prácticas sobre procesos, puertos y restauración. Puedes empezar tras el módulo 2 y retomar las comprobaciones en los módulos 7 y 8. Queda fuera de las 48 horas del curso.

## Biblioteca de recursos recomendados

### Ruta pedagógica

- [Linux Foundation — Introduction to Linux](https://training.linuxfoundation.org/training/introduction-to-linux/)
- [MIT — The Missing Semester](https://missing.csail.mit.edu/)
- [Cisco Networking Academy — Networking Basics](https://www.netacad.com/courses/networking-basics)
- [MDN — HTTP](https://developer.mozilla.org/es/docs/Web/HTTP)
- [Docker — Get Started](https://docs.docker.com/get-started/)
- [Docker Compose — Getting Started](https://docs.docker.com/compose/gettingstarted/)
- [GitHub Skills](https://skills.github.com/)
- [Roadmap.sh — Proyectos DevOps](https://roadmap.sh/devops/projects)

### Documentación oficial de infraestructura

- [Nginx: reverse proxy](https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy/)
- [Caddy: reverse proxy](https://caddyserver.com/docs/quick-starts/reverse-proxy)
- [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve)
- [Cloudflare Tunnel](https://developers.cloudflare.com/tunnel/)
- [Cloudflare Zero Trust](https://developers.cloudflare.com/cloudflare-one/)
- [GitHub Actions](https://docs.github.com/en/actions)
- [OWASP Top 10](https://owasp.org/Top10/)
- [Google SRE Book](https://sre.google/sre-book/)
- [OpenClaw: código y documentación](https://github.com/openclaw/openclaw)

---

## Registro de progreso

| Módulo | Estado | Fecha | Evidencia o enlace |
|:--|:--|:--|:--|
| 0 | Pendiente | | |
| 1 | Pendiente | | |
| 2 | Pendiente | | |
| 3 | Pendiente | | |
| 4 | Pendiente | | |
| 5 | Pendiente | | |
| 6 | Pendiente | | |
| 7 | Pendiente | | |
| 8 | Pendiente | | |
| 9 | Pendiente | | |

> **Nota editorial:** los enlaces externos pueden cambiar; consulta siempre los requisitos y versiones actuales antes de repetir un procedimiento. Este material es una guía didáctica, no un procedimiento aprobado para producción.