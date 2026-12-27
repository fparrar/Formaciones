# Proyecto final · Recuperar una portada sin perder el control del servidor

[Índice](README.md) · Evaluación adicional de 6 horas · VM de laboratorio

Una biblioteca publica un catálogo estático. Tras una actualización alguien ve una página antigua y otro usuario informa de un error. Debes separar fallos de conectividad, versión y permisos. El objetivo es que otra persona pueda reconstruir el servicio con tus instrucciones.

## Contrato de aceptación

- La petición local a `http://127.0.0.1:18087/index.html` devuelve HTTP 200 y exactamente `aula-v1` con salto de línea.
- La aplicación funciona sin root. Solo escucha en loopback y su raíz no contiene copias, claves ni registros.
- Existe una copia comprobada en una ruta distinta. Se conserva la versión alterada durante la investigación.
- Tras dos ejecuciones consecutivas de Ansible, la segunda informa de cero cambios. La recuperación de laboratorio tarda menos de diez minutos desde la detección.

## Plan de ejecución

1. **Inventario, 45 min.** Registra distribución, PID 1, usuario, capacidad de la raíz, dirección de escucha y puerto libre. Dibuja el recorrido de una petición y señala dónde se comprueban permisos.
2. **Despliegue, 75 min.** En una carpeta privada nueva guarda [el playbook](laboratorios/sitio.yml) y [el inventario](laboratorios/inventario.ini). Aplica la configuración del capítulo 17. Sirve la carpeta web mediante una unidad de usuario basada en el capítulo 5. Ajusta el directorio a la ruta absoluta de la carpeta web y el puerto a 18087. Pon a la unidad el nombre biblioteca.service.
3. **Prueba y copia, 60 min.** Guarda el comprobador siguiente fuera de web. Registra el resultado sano. Crea una copia con manifiesto del contenido y de la unidad siguiendo el capítulo 10. Simula la restauración en otra carpeta.
4. **Incidentes, 90 min.** Provoca cada fallo por separado y recupera el estado sano antes del siguiente. Detén la unidad. Renombra index.html dentro de web. Por último, introduce otra versión en el archivo sin cambiar su nombre. Cronometra cada caso y apunta la primera evidencia útil.
5. **Entrega, 90 min.** Repite el despliegue, registra la segunda ejecución, demuestra la recuperación y explica cómo trasladarías la aplicación a dos réplicas. Incluye la ubicación de datos persistentes, la prueba de preparación y la estrategia de reversión.

## Comprobador de aceptación

~~~bash
#!/usr/bin/env bash
set -u
temporal=$(mktemp -d) || exit 4
trap 'rm -f "$temporal/cuerpo" "$temporal/esperado"; rmdir "$temporal"' EXIT
printf 'aula-v1\n' > "$temporal/esperado"
url=http://127.0.0.1:18087/index.html
codigo=$(curl --noproxy '*' -sS --max-time 3 -o "$temporal/cuerpo" -w '%{http_code}' "$url") || exit 1
echo "HTTP $codigo"
[[ $codigo == 200 ]] || exit 2
cmp -s "$temporal/esperado" "$temporal/cuerpo" || exit 3
echo 'Version correcta'
~~~

Ejecuta `bash comprobar.sh` y a continuación `echo "$?"`. Conserva el cuerpo alterado en la carpeta de evidencias antes de reparar. No publiques registros que identifiquen tu equipo.

<details>
<summary>Solución de referencia y diagnóstico</summary>

| Estado | Evidencia | Intervención mínima |
|---|---|---|
| 1 | curl falla y ss no muestra escucha | Revisa la unidad y arranca biblioteca.service |
| 2 | HTTP 404 y la ruta falta | Recupera el nombre o restaura el archivo verificado |
| 3 | HTTP 200 con contenido distinto | Conserva la versión alterada y aplica el playbook |
| 4 | No se pudo crear el directorio temporal | Revisa permisos y capacidad de la ruta temporal |
| 0 | Código y bytes coinciden | Confirma el alcance de red y registra el tiempo |

La orden de arranque es `systemctl --user start biblioteca.service`. Para corregir contenido desde la carpeta del proyecto usa `ansible-playbook -i inventario.ini sitio.yml`. Vuelve a ejecutar el comprobador tras cada acción. Comprueba con `ss -ltn 'sport = :18087'` que la columna local no muestra una escucha global. Al terminar detén la unidad y revierte la VM de prácticas.

</details>

## Rúbrica sobre 100

| Evidencia | Puntos |
|---|---:|
| Inventario y diagrama con rutas, puerto y proceso | 10 |
| Despliegue reproducible sin privilegios y acceso limitado | 20 |
| Copia, restauración separada y comparación de contenido | 20 |
| Tres diagnósticos con evidencia previa y posterior, 10 por caso | 30 |
| Automatización repetible y segunda ejecución sin cambios | 10 |
| Cronología, propuesta de dos réplicas y reversión | 10 |

Objetivo de aprobado: 75 puntos, con recuperación verificada y sin exposición de secretos. Si falla la restauración, repite el ejercicio antes de considerar operativo el servicio.
