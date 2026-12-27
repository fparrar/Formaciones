# 1. Instalar Linux y entender el arranque

[Índice](README.md) · [Siguiente →](02-shell.md) · 3 h

**Meta.** Construir un servidor de pruebas que puedas apagar, recuperar y reconocer sin confundirlo con el ordenador anfitrión.

## Del encendido a la consola

Linux es el núcleo que reparte CPU y memoria, controla dispositivos y aplica permisos. Una distribución combina ese núcleo con instalador, utilidades, repositorios y un calendario de mantenimiento. Ubuntu Server y Debian usan paquetes DEB y APT. Fedora usa RPM y DNF. Para el curso usaremos Ubuntu Server 24.04 LTS en una VM. Una instalación sin escritorio consume menos recursos y obliga a saber operar por consola.

En un arranque UEFI, el firmware elige una entrada que apunta a un cargador en la partición EFI. El cargador inicia el núcleo y una imagen temporal llamada *initramfs*. Esta aporta los controladores necesarios para encontrar y montar la raíz definitiva. En Ubuntu, systemd se convierte en el proceso 1 y activa unidades hasta alcanzar el objetivo de arranque. Un error anterior al cargador y una unidad fallida tras iniciar sesión requieren diagnósticos distintos.

## Laboratorio · Primera instalación

1. Descarga la ISO de Ubuntu Server para la arquitectura de tu equipo desde [Ubuntu Server](https://ubuntu.com/download/server). Compara su SHA-256 con el publicado para esa versión. En PowerShell usa `Get-FileHash .\nombre.iso` sustituyendo el nombre. Si difieren, detente.
2. En un hipervisor crea una VM llamada `aula-linux` con 2 CPU virtuales, 4 GiB de RAM, red NAT y **un disco virtual nuevo de 32 GiB**. No conectes discos físicos. Monta la ISO como lector virtual y arranca.
3. Elige idioma y teclado. Acepta DHCP y comprueba que aparece una dirección. Usa el disco guiado solo si ves el disco virtual de 32 GiB. La opción LVM permite separar el espacio reservado del que ya usa la raíz.
4. Crea un usuario `alumno` con contraseña propia, omite SSH por ahora y completa la instalación. Expulsa la ISO al reiniciar. Entra por la consola de la VM.

~~~bash
cat /etc/os-release
uname -r
ps -p 1 -o comm=
findmnt -no SOURCE,FSTYPE /
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
ip -br address
~~~

`uname` identifica el núcleo, mientras que `os-release` identifica la distribución. Si la raíz aparece en `/dev/mapper`, busca el volumen de tipo lvm en el árbol de bloques. Anota ambos nombres. Apaga la VM con `sudo systemctl poweroff` y crea una instantánea llamada `base-limpia` desde el hipervisor. Arranca otra vez sin la ISO.

## Reto resuelto

**Tras reiniciar vuelve el instalador. ¿Reinstalas?** Primero revisa el orden de arranque y expulsa la ISO. Si no encuentra el disco, comprueba que sigue asociado y se conserva el modo UEFI usado al instalar. Si aparece una consola de emergencia de systemd, ya se cargó el núcleo. Consulta `systemctl --failed` y `journalctl -b -p err`.

**Entrega.** Dibuja la cadena firmware → cargador → núcleo → raíz → PID 1 con los valores de tu máquina. WSL permite ensayar comandos, pero el arranque, el disco virtual y la recuperación se practican en la VM.

---

[Índice](README.md) · [Siguiente →](02-shell.md)
