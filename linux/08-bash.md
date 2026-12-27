# 8. Bash para tareas de administración

[← Anterior](07-redes.md) · [Índice](README.md) · [Siguiente →](09-seguridad.md) · 5 h

**Meta.** Escribir una comprobación que sirva tanto a una persona como a un sistema de monitorización.

## Diseñar el contrato

Un programa recibe argumentos en `$1`, `$2` y sucesivos. `$#` cuenta los argumentos y `"$@"` conserva sus límites. Una función agrupa instrucciones y devuelve un estado. El cero expresa éxito. `if` evalúa ese estado, no el texto que aparece en pantalla. `$?` cambia al ejecutar la siguiente orden.

Separa los datos por la salida estándar y los diagnósticos por la salida de error. Con `set -u` Bash detecta variables sin inicializar y `pipefail` evita ocultar errores de etapas previas de una tubería. Gestiona explícitamente las condiciones esperadas. Una alerta de capacidad debe poder distinguirse de un fallo al medir.

## Laboratorio · Vigilar el espacio

Trabaja en un directorio nuevo. Crea el siguiente script. El delimitador entre comillas conserva las variables hasta que se ejecute el archivo.

~~~bash
d=$(mktemp -d)
cd "$d"
cat > espacio.sh <<'SCRIPT'
#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
if (( $# != 2 )); then
  echo 'Uso: espacio.sh RUTA UMBRAL' >&2
  exit 2
fi
ruta=$1
limite=$2
if ! [[ $limite =~ ^([0-9]|[1-9][0-9]|100)$ ]]; then
  echo 'Se requiere un entero de 0 a 100' >&2
  exit 2
fi
if ! uso=$(df -P -- "$ruta" | awk 'NR==2 {gsub(/%/,"",$5); print $5}'); then
  exit 2
fi
if ! [[ $uso =~ ^[0-9]+$ ]]; then
  echo 'Medida no disponible' >&2
  exit 2
fi
printf '%s %s%%\n' "$ruta" "$uso"
if (( uso >= limite )); then exit 1; fi
exit 0
SCRIPT
chmod u+x espacio.sh
bash -n espacio.sh
./espacio.sh / 0
echo "$?"
./espacio.sh / 101
echo "$?"
~~~

El primer caso obliga a devolver 1. El segundo devuelve 2 antes de medir. `df -P` facilita una línea por sistema de archivos. Este ejemplo presupone dispositivos habituales de Ubuntu con nombre de origen sin espacios. Si automatizas otros formatos, selecciona explícitamente la columna de porcentaje con GNU df.

## Práctica de integración

~~~bash
mkdir "con espacios"
for ruta in / "con espacios" "$d/ausente"; do
  if ./espacio.sh "$ruta" 95 >>medidas 2>>errores; then
    echo "$ruta: normal"
  else
    codigo=$?
    echo "$ruta: estado $codigo"
  fi
done
cat medidas
cat errores
~~~

El bucle realiza tres comprobaciones sin separar el segundo nombre. La ruta ausente debe dar 2. La tubería transmite la salida de df a awk sin archivos intermedios. Para programarlo cada hora, prueba primero con rutas absolutas y un entorno mínimo, registra fecha y estado, y decide quién recibirá las alertas.

**Reto resuelto.** Si el umbral es 85 y la ocupación también, el operador `>=` genera alerta. Para alertar solo al superarlo se usa `>` dentro del contexto aritmético. Entrega una tabla de pruebas con 0, 101, una ruta inexistente y un umbral normal.

---

[← Anterior](07-redes.md) · [Índice](README.md) · [Siguiente →](09-seguridad.md)
