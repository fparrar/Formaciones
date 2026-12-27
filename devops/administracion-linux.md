# Administración de Linux con un servicio de prueba

[Volver al curso de DevOps](curso-devops.md) · Ampliación opcional · Nivel inicial a intermedio

**Objetivo.** Al recibir un aviso de que una web ha dejado de responder, averigua qué ha fallado, recupera el servicio y demuestra que devuelve el contenido correcto. Después decide qué parte del procedimiento automatizarías.

**Lectura de referencia.** Alexandru Calcatinge y Julian Balog, *Mastering Linux Administration*, 2.ª edición, Packt, 2024. Las páginas de la tabla indican el inicio de cada capítulo según el contador del PDF, incluida la portada. Las prácticas de esta guía son propias.

## Qué estudiar según el problema

Para seguir el itinerario completo, abre el [curso de Administración de Linux](../linux/README.md), con 17 capítulos, laboratorios y proyecto final.

| Pregunta de trabajo | Capítulo y página del PDF | Cuándo usarlo en DevOps |
|---|---|---|
| ¿Cómo preparo una máquina que pueda reconstruir? | 1 · p. 24 · Instalación | Antes del módulo 1 |
| ¿Qué ruta utiliza el proceso y quién puede recorrerla? | 2 · p. 52 · Shell y sistema de archivos | Módulo 1 |
| ¿De qué paquete procede el ejecutable? | 3 · p. 96 · Gestión de software | Módulo 1 |
| ¿Con qué usuario y grupos se ejecuta? | 4 · p. 130 · Cuentas y permisos | Módulos 1 y 8 |
| ¿Quién inicia el proceso y cómo se detiene? | 5 · p. 176 · Procesos, demonios y señales | Módulo 1 |
| ¿Quedan bloques e inodos en el volumen correcto? | 6 · p. 208 · Discos y sistemas de archivos | Módulos 4 y 8 |
| ¿Hay ruta, resolución de nombres y un puerto en escucha? | 7 · p. 236 · Redes | Módulo 2 |
| ¿Cómo convierto la comprobación en un script repetible? | 8 · p. 286 · Bash | Módulo 7 |
| ¿Qué acceso necesita realmente el servicio? | 9 · p. 344 · Seguridad | Módulos 6 y 8 |
| ¿Qué puedo restaurar y cómo valido el resultado? | 10 · p. 404 · Diagnóstico y recuperación | Módulo 8 |
| ¿Qué aísla una máquina virtual? | 11 · p. 438 · Virtualización | Preparación del laboratorio |
| ¿Qué datos sobreviven al reemplazar un contenedor? | 12 · p. 466 · Docker | Módulo 4 |
| ¿Quién asigna direcciones, resuelve nombres o comparte archivos? | 13 · p. 492 · DHCP, DNS, Samba y NFS | Ampliación del módulo 2 |
| ¿De qué se encarga el proveedor y de qué me encargo yo? | 14 · p. 522 · Nube | Antes del proyecto final |
| ¿Qué recursos necesitaría en AWS o Azure? | 15 · p. 542 · Despliegue | Diseño del proyecto final |
| ¿Cómo se reemplazan réplicas sin perder el punto de acceso? | 16 · p. 594 · Kubernetes | Después del módulo 4 |
| ¿Cómo consigo que dos máquinas queden configuradas igual? | 17 · p. 654 · Ansible | Después del módulo 7 |

## Práctica 1 · Establecer una referencia

Usa una VM Ubuntu de pruebas con Bash, Python 3, curl e iproute2. Abre una terminal y mantenla abierta durante las tres prácticas. Trabaja sin sudo. Comprueba con `ss -ltn 'sport = :18080'` que el puerto está libre. Si aparece una escucha, utiliza otro puerto libre en la variable siguiente.

```bash
puerto=18080
lab=$(mktemp -d)
mkdir "$lab/web" "$lab/copia"
printf 'version=1\n' > "$lab/web/index.html"
cp "$lab/web/index.html" "$lab/copia/index.html"
url="http://127.0.0.1:$puerto/index.html"

iniciar_web() {
  python3 -m http.server "$puerto" --bind 127.0.0.1 --directory "$lab/web" \
    >>"$lab/web.log" 2>&1 &
  servidor=$!
}

iniciar_web
```

Cuando vuelva el prompt, ejecuta el siguiente bloque. El servidor solo escucha dentro de la VM. El registro y la copia quedan fuera del directorio publicado.

```bash
ps -p "$servidor" -o pid,user,stat,args
ss -ltnp "sport = :$puerto"
curl -fsS --max-time 3 "$url"
tail "$lab/web.log"
```

Debes ver el proceso de Python, una escucha en la dirección local, el texto `version=1` y una petición con código 200. Si Python termina al arrancar, lee el registro antes de continuar. Comprueba que el PID de la escucha coincide con el proceso iniciado.

## Práctica 2 · Distinguir dos averías

**Caso A. Falta el archivo.** Predice si cambiará el puerto en escucha antes de ejecutar la prueba.

```bash
mv "$lab/web/index.html" "$lab/index.retirado"
curl -sS --max-time 3 -o /dev/null -w '%{http_code}\n' "$url"
ss -ltnp "sport = :$puerto"
tail -n 3 "$lab/web.log"
```

El 404 demuestra que un servidor HTTP respondió. En este caso la URL solicita un archivo que ya no está en la raíz publicada. Reiniciar Python dejaría el mismo fallo. Recupera el archivo desde la copia y comprueba los bytes que recibe el cliente.

```bash
cp "$lab/copia/index.html" "$lab/web/index.html"
curl -fsS --max-time 3 "$url" -o "$lab/respuesta" &&
  cmp "$lab/copia/index.html" "$lab/respuesta" && echo 'Contenido recuperado'
```

**Caso B. Se detiene el proceso.** Usa el PID de la misma sesión de Bash. La señal TERM solicita que el servidor termine.

```bash
kill -TERM "$servidor"
wait "$servidor" || true
ss -ltn "sport = :$puerto"
curl -sS --max-time 3 -o /dev/null -w '%{http_code}\n' "$url"
```

Ahora se espera un error de conexión. El valor 000 de curl indica que no recibió un código HTTP. No habrá una petición nueva en el registro del servidor detenido. Ejecuta `iniciar_web` de nuevo y espera a que aparezca la escucha antes de seguir.

## Práctica 3 · Detectar una respuesta incorrecta aunque llegue un 200

```bash
comprobar_web() {
  curl -fsS --max-time 3 "$url" -o "$lab/respuesta" || return 1
  cmp -s "$lab/copia/index.html" "$lab/respuesta" || return 2
  return 0
}

printf 'version=incorrecta\n' > "$lab/web/index.html"
comprobar_web; echo "Resultado: $?"
cp "$lab/copia/index.html" "$lab/web/index.html"
comprobar_web; echo "Resultado: $?"
```

La primera prueba debe devolver 2 y la segunda 0. El código 1 agrupa errores de transferencia y respuestas HTTP que curl considera fallidas. Para distinguirlos, conserva el mensaje de curl y revisa el registro. En una aplicación dinámica compara un campo estable en vez del documento completo.

Al terminar, detén el proceso con `kill -TERM "$servidor"`. Puedes consultar la ubicación de las evidencias con `echo "$lab"`. La copia local sirve para practicar la restauración de un archivo. Perder la VM también destruiría esa copia.

## Ampliación · Del laboratorio a la operación

| Reto | Prueba de aceptación |
|---|---|
| Diagnosticar falta de espacio | Compara `findmnt -T "$lab"`, `df -h "$lab"` y `df -i "$lab"`. Identifica el volumen y explica cómo podría agotarse el número de archivos aun quedando espacio. |
| Pasar a un servicio gestionado | En una VM con systemd, identifica el usuario, el directorio y el comando de inicio de una unidad de pruebas con `systemctl cat`. Contrasta su estado con `journalctl -u` seguido del nombre de la unidad. |
| Separar datos y ejecución | Repite el caso A con Docker y un directorio montado desde la VM. Explica por qué recrear el contenedor no recupera un archivo ausente del montaje. |
| Diseñar una migración sin contratar recursos | Dibuja la red, el cómputo, el almacenamiento y la copia externa en AWS o Azure. Indica quién restaura cada elemento y qué recursos seguirían generando coste al detener la VM. |
| Ensayar Kubernetes y Ansible | En un clúster local, observa cómo un Deployment repone una réplica y cómo un Service mantiene el acceso. En una VM desechable, aplica dos veces un playbook que gestione el archivo. La segunda ejecución debe terminar sin cambios. |

**Entrega para el módulo 9.** Registra para cada fallo el síntoma, la evidencia, la causa, la acción mínima y la comprobación posterior. Incluye una respuesta a esta pregunta: si el proceso está activo y devuelve HTTP 200, ¿qué evidencia te falta para dar por recuperado el servicio?
