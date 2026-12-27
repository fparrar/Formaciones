# 6. Discos, sistemas de archivos y LVM

[← Anterior](05-procesos.md) · [Índice](README.md) · [Siguiente →](07-redes.md) · 5 h

**Meta.** Localizar el límite de capacidad y montar un sistema de archivos sin escribir en ningún disco físico de prácticas.

## Las capas de almacenamiento

Un dispositivo ofrece bloques. GPT describe particiones dentro del dispositivo. Un sistema de archivos como ext4 organiza bloques en directorios, inodos y datos. Un montaje inserta ese árbol en una ruta. Montar sobre una carpeta con contenido oculta temporalmente los nombres anteriores. Desmontar devuelve la vista original.

LVM añade una capa opcional. Un volumen físico (PV) aporta espacio a un grupo (VG). El grupo reparte extensiones entre volúmenes lógicos (LV). Cada LV puede alojar un sistema de archivos. Aumentar el disco virtual, extender la partición, ampliar el PV, asignar espacio al LV y ampliar el sistema de archivos son operaciones distintas. Antes de cambiar nada identifica cuál limita el crecimiento.

~~~bash
lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS
findmnt -T /var/log
df -hT /var/log
df -i /var/log
du -sh /var/log 2>/dev/null
~~~

`df` consulta el sistema de archivos entero. `du` recorre nombres visibles y puede omitir rutas inaccesibles. Un archivo borrado que sigue abierto cuenta en df hasta que el último proceso lo cierre. Con lsof instalado, `sudo lsof +L1` ayuda a localizarlo.

## Laboratorio · Un disco dentro de un archivo

Solo en la VM. Necesitas e2fsprogs, util-linux y sudo. El destino de mkfs es el archivo regular recién creado. **Nunca sustituyas la ruta por un dispositivo real.** Ejecuta por bloques y detente ante cualquier error.

~~~bash
d=$(mktemp -d)
mkdir "$d/montaje"
echo exterior > "$d/montaje/antes"
truncate -s 128M "$d/disco.img"
test -f "$d/disco.img" && mkfs.ext4 -q "$d/disco.img"
sudo mount -o loop,nodev,nosuid,noexec "$d/disco.img" "$d/montaje"
~~~

~~~bash
findmnt -M "$d/montaje"
mountpoint -q "$d/montaje" && echo interior | sudo tee "$d/montaje/dentro"
ls "$d/montaje"
df -hT "$d/montaje"
sudo umount "$d/montaje"
cat "$d/montaje/antes"
~~~

Mientras esté montado verás dentro y normalmente lost+found. Después vuelve antes. El archivo imagen conserva el contenido interior. Repite el montaje con `-o loop,ro,nodev,nosuid,noexec`, lee dentro y desmonta. Si está ocupado, cambia el directorio actual fuera del montaje y comprueba los procesos que lo usan.

## Reto de capacidad

En instalaciones con LVM ejecuta `sudo pvs`, `sudo vgs` y `sudo lvs`. Un VG de 60 GiB con 8 GiB libres y un LV de 40 GiB necesita que ese LV llegue a 52 GiB. ¿Es suficiente? Faltan 4 GiB en el grupo incluso antes de reservar margen. Ampliar ext4 por sí solo no crea esos bloques. En otras instalaciones dibuja las mismas capas en papel.

**Entrega.** Árbol de dispositivos, espacio e inodos libres, prueba de ambos montajes y cálculo de capacidad.

---

[← Anterior](05-procesos.md) · [Índice](README.md) · [Siguiente →](07-redes.md)
