# 2. Shell, rutas y sistema de archivos

[← Anterior](01-instalacion.md) · [Índice](README.md) · [Siguiente →](03-paquetes.md) · 4 h

**Meta.** Encontrar registros, resumirlos y explicar por qué un mismo archivo puede aparecer con nombres diferentes.

## Cómo interpreta Bash una orden

La terminal transporta caracteres. Bash interpreta las palabras, expande variables y comodines, aplica redirecciones y ejecuta programas. Una ruta absoluta empieza por `/`. Una relativa parte del directorio actual. `.` significa aquí y `..` sube un nivel. Las comillas dobles conservan espacios al expandir variables. Las simples protegen el texto literalmente.

En `/etc` viven configuraciones, en `/var/log` registros, en `/home` directorios personales y en `/run` el estado temporal de servicios. `/proc` expone información del núcleo. El archivo `/proc/uptime` cambia sin que nadie edite un documento en disco.

Cada proceso recibe entrada estándar (0), salida (1) y errores (2). Una tubería conecta la salida de una orden con la entrada de otra. `>` sustituye, `>>` añade y `2>` separa errores. Antes de redirigir a un archivo, recuerda que Bash puede truncarlo incluso antes de ejecutar la orden.

## Laboratorio · Un informe reproducible

~~~bash
d=$(mktemp -d)
cd "$d"
mkdir "datos web"
printf '%s\n' '200 /' '404 /logo' '200 /' '503 /api' > "datos web/acceso.log"
cut -d' ' -f1 "datos web/acceso.log" | sort | uniq -c > informe
cat informe
find . -type f -name '*.log'
grep -n '^5' "datos web/acceso.log"
~~~

`cut` extrae el primer campo. `uniq -c` solo agrupa líneas consecutivas, por eso ordenamos antes. Debes obtener dos 200, un 404 y un 503. El patrón de `find` va entre comillas para que la búsqueda la haga find dentro de cada directorio. Abre `nano informe`, añade un comentario, guarda con Ctrl+O y Enter, y sal con Ctrl+X. Regenera el informe para observar qué cambio se pierde.

## Experimento · Enlaces

~~~bash
ln informe fijo
ln -s informe puntero
ls -li informe fijo puntero
mv informe anterior
cat fijo
readlink puntero
test -e puntero || echo 'Destino ausente'
mv anterior informe
~~~

El directorio asocia nombres con inodos. El enlace duro comparte el inodo y conserva el contenido aunque cambie otro nombre. El simbólico guarda una ruta que puede dejar de existir. No crees enlaces duros entre sistemas de archivos distintos.

**Reto.** Guarda solo errores de servidor en otro fichero y cuenta las líneas. ¿Qué indica que grep termine en 1?

**Solución.** `grep '^5[0-9][0-9] ' "datos web/acceso.log" > fallos` y `wc -l < fallos` producen una línea. El estado 1 de grep significa que no hubo coincidencias. Un fallo de lectura suele devolver 2. Entrega el informe, el recuento y los números de inodo.

---

[← Anterior](01-instalacion.md) · [Índice](README.md) · [Siguiente →](03-paquetes.md)
