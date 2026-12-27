# 15. Desplegar una máquina Linux en AWS y Azure

[← Anterior](14-nube.md) · [Índice](README.md) · [Siguiente →](16-kubernetes.md) · 4 h

**Meta.** Traducir un mismo diseño a dos proveedores, verificar el primer arranque y preparar la retirada de los recursos.

## Del diseño a los objetos

| Función | AWS | Azure |
|---|---|---|
| Aislar una red y elegir un segmento | VPC y subred | Red virtual y subred |
| Ejecutar Linux | Instancia EC2 y AMI | Máquina virtual e imagen |
| Mantener el disco del sistema | Volumen EBS | Disco administrado |
| Filtrar tráfico | Grupo de seguridad | Grupo de seguridad de red (NSG) |
| Conceder identidad a la carga | Rol mediante perfil de instancia | Identidad administrada |
| Agrupar lo creado | Etiquetas y un inventario por región | Grupo de recursos y etiquetas |

El plano de control crea la VM. El plano de datos transporta el tráfico. Que el portal diga que está en ejecución no demuestra que haya finalizado cloud-init ni que la aplicación responda. La identidad del operador que crea recursos también es distinta de la identidad que usa la aplicación.

## Práctica local obligatoria · Probar el artefacto

Prepara un directorio nuevo. Este archivo de datos de usuario crea una página local con una versión y habilita una unidad. La imagen de destino debe traer systemd, Python 3 y cloud-init. No incluyas secretos en los datos de usuario.

~~~yaml
#cloud-config
write_files:
  - path: /opt/aula/index.html
    permissions: '0644'
    content: |
      aula-cloud-v1
  - path: /etc/systemd/system/aula-cloud.service
    permissions: '0644'
    content: |
      [Unit]
      Description=Aula cloud
      [Service]
      User=nobody
      WorkingDirectory=/opt/aula
      ExecStart=/usr/bin/python3 -m http.server 18084 --bind 127.0.0.1
      Restart=on-failure
      [Install]
      WantedBy=multi-user.target
runcmd:
  - [systemctl, daemon-reload]
  - [systemctl, enable, --now, aula-cloud.service]
~~~

Guárdalo como `aula.yaml`. En una VM Ubuntu con `cloud-init` y `python3-yaml` instalados, valida y extrae el contenido sin escribir en rutas del sistema.

~~~bash
cloud-init schema --config-file aula.yaml
d=$(mktemp -d)
python3 - "$d" <<'PY'
import pathlib, sys, yaml
cfg = yaml.safe_load(pathlib.Path("aula.yaml").read_text())
for item in cfg["write_files"]:
    name = pathlib.Path(item["path"]).name
    (pathlib.Path(sys.argv[1]) / name).write_text(item["content"])
PY
systemd-analyze verify "$d/aula-cloud.service"
python3 -m http.server 18084 --bind 127.0.0.1 --directory "$d"
~~~

Desde otra consola consulta `curl -fsS http://127.0.0.1:18084/index.html`. Debe devolver aula-cloud-v1. Detén el proceso con Ctrl+C. Esta prueba verifica la página y la definición de la unidad por separado. La ejecución de runcmd se comprueba en un primer arranque real. Para completar la ruta sin coste usa el mecanismo de datos de usuario de una VM cloud local del capítulo 11 o documenta los pasos y valida ambos diseños en la tabla.

## Despliegue opcional con coste

Utiliza solo una cuenta de laboratorio autorizada. Comprueba región, cuota, tarifa, permisos y presupuesto. Una alerta de gasto no impone un límite. Los pasos presuponen una subred privada y un método administrativo ya probado, como una VPN de laboratorio. Si no existen, completa la ruta local.

1. **AWS.** En EC2 elige lanzar una instancia. Etiquétala aula-linux y anota región e ID. Selecciona una AMI oficial Ubuntu Server compatible con cloud-init, arquitectura adecuada y tamaño pequeño. Elige la clave pública de laboratorio, subred privada y sin IP pública. Limita la entrada SSH al origen privado de administración. Revisa si el volumen raíz se eliminará al terminar. En detalles avanzados pega el YAML como datos de usuario. Revisa el resumen antes de lanzar.
2. **Azure.** Crea un grupo de recursos exclusivo para la práctica. En Máquinas virtuales selecciona Ubuntu Server, tamaño y región. Configura usuario y clave pública. Selecciona la subred privada, sin IP pública, y limita el puerto 22 en el NSG al origen administrativo. Introduce el mismo YAML como datos personalizados de cloud-init. Revisa disco, interfaz y opciones de eliminación antes de crear.
3. **En cada VM.** Desde la red administrativa, valida la huella de host por un canal de confianza. Accede mediante `ssh usuario@IP_PRIVADA` con la identidad elegida y ejecuta el bloque siguiente. No abras 18084 al exterior.

~~~bash
cloud-init status --wait
systemctl is-enabled aula-cloud
systemctl is-active aula-cloud
curl -fsS http://127.0.0.1:18084/
sudo journalctl -u aula-cloud -b -n 10 --no-pager
~~~

**Incidencia.** Si cloud-init finaliza con errores, revisa `/var/log/cloud-init-output.log` localmente. Si la unidad está activa pero falla el acceso desde tu portátil, recuerda que escucha en loopback. Para verla usa `ssh -N -L 18085:127.0.0.1:18084 usuario@IP_PRIVADA` y consulta el puerto 18085 de tu portátil. Cierra el túnel con Ctrl+C.

**Retirada.** En AWS termina exclusivamente la instancia de prácticas y revisa volúmenes, instantáneas y direcciones remanentes. En Azure inspecciona el grupo y elimina solo los recursos de la práctica. No borres una red compartida. Revisa después el inventario y los costes. Entrega la equivalencia de recursos, el resultado local y, si desplegaste, la evidencia de retirada.

Referencias opcionales de parámetros: [EC2](https://docs.aws.amazon.com/cli/latest/reference/ec2/run-instances.html) y [Azure VM](https://learn.microsoft.com/en-us/cli/azure/vm?view=azure-cli-latest).

---

[← Anterior](14-nube.md) · [Índice](README.md) · [Siguiente →](16-kubernetes.md)
