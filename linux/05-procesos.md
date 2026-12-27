# 5. Procesos, señales y servicios con systemd

[← Anterior](04-permisos.md) · [Índice](README.md) · [Siguiente →](06-almacenamiento.md) · 4 h

**Meta.** Distinguir un proceso vivo de un servicio útil y recuperar una unidad fallida.

## Ciclo de vida

Un proceso tiene PID, padre, credenciales, descriptores de archivo y un espacio de memoria. El planificador reparte CPU entre tareas ejecutables. En `ps`, R significa ejecutable, S espera interrumpible, D suele indicar espera no interrumpible de E/S y Z significa que el hijo terminó y el padre todavía no recogió su estado. Un zombi no consume CPU ni responde a señales.

Una tubería comunica bytes. Una señal notifica un evento. TERM pide terminar y permite realizar limpieza. KILL lo impone sin permitirla. Antes de señalizar, verifica PID y comando. Para servicios supervisados usa el gestor, que conoce todos los procesos de la unidad y su política de reinicio.

~~~bash
sleep 300 &
pid=$!
ps -o pid,ppid,stat,etime,cmd -p "$pid"
kill -TERM "$pid"
wait "$pid"
echo "$?"
~~~

Bash suele devolver 143, que corresponde a 128 más la señal 15. Ejecuta las órdenes en una consola interactiva sin salida automática por error.

## Laboratorio · Una web de usuario

Usa una sesión normal de la VM con `systemctl --user status` operativo. Comprueba que 18081 está libre y que no existe ya una unidad llamada aula-web. En esta práctica no emplees sudo.

~~~bash
mkdir -p "$HOME/aula-web" "$HOME/.config/systemd/user"
printf 'aula-v1\n' > "$HOME/aula-web/index.html"
cat > "$HOME/.config/systemd/user/aula-web.service" <<'UNIT'
[Unit]
Description=Web local del curso

[Service]
WorkingDirectory=%h/aula-web
ExecStart=/usr/bin/python3 -m http.server 18081 --bind 127.0.0.1
Restart=on-failure
RestartSec=3
UNIT
systemctl --user daemon-reload
systemctl --user start aula-web
systemctl --user status aula-web --no-pager
~~~

Cuando esté lista, prueba `curl -fsS http://127.0.0.1:18081/`. Debe devolver aula-v1. `daemon-reload` relee definiciones. `start` ejecuta la unidad y `restart` sustituye la instancia en ejecución. Habilitar el arranque automático requiere además una sección Install apropiada y `enable`. Aquí la unidad dura como máximo lo que dure el gestor de usuario.

## Incidencia resuelta

Detén la unidad con `systemctl --user stop aula-web`. Renombra `~/aula-web` a `~/aula-web.pausa` y arranca de nuevo. Busca `CHDIR` en `journalctl --user -u aula-web -n 20 --no-pager`. El gestor falla antes de lanzar Python porque no encuentra el directorio. Detén la unidad para cortar los reintentos, recupera el nombre, ejecuta `systemctl --user reset-failed aula-web` y arranca. Entrega la línea del fallo y el cuerpo recibido después. Termina con `systemctl --user stop aula-web`.

---

[← Anterior](04-permisos.md) · [Índice](README.md) · [Siguiente →](06-almacenamiento.md)
