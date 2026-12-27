# 13. Servicios de red: SSH, DNS, DHCP, NFS y Samba

[← Anterior](12-docker.md) · [Índice](README.md) · [Siguiente →](14-nube.md) · 6 h

**Meta.** Administrar un servidor de pruebas, resolver su nombre y elegir cómo compartir datos.

## Qué necesita un cliente

DHCP entrega parámetros de red mediante descubrimiento, oferta, solicitud y confirmación de concesión. DNS resuelve nombres de forma independiente. SSH proporciona un canal autenticado y cifrado para operar. NFS expone un árbol de archivos a clientes compatibles y Samba implementa SMB para clientes como Windows. El orden ayuda a diagnosticar: comprueba dirección, ruta, nombre, puerto, identidad y permisos.

Usa una VM aislada con consola local. Para esta práctica instala `openssh-server dnsmasq-base dnsutils nfs-kernel-server samba smbclient` con APT en una red de laboratorio protegida. Los paquetes pueden iniciar servicios. Tras descargarlos desconecta el adaptador externo y conserva loopback. Restaura la instantánea al terminar.

## Práctica 1 · SSH local

~~~bash
sudo sshd -t
sudo systemctl start ssh
sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
d=$(mktemp -d)
ssh-keygen -t ed25519 -f "$d/aula" -C aula-local
ssh-copy-id -i "$d/aula.pub" "$USER@127.0.0.1"
ssh -o IdentitiesOnly=yes -i "$d/aula" "$USER@127.0.0.1" 'id; hostname'
~~~

Elige una frase de paso. Compara la huella de host presentada con la de la consola antes de aceptar. La clave de host identifica al servidor. Tu clave personal identifica al usuario. Si se permite solo autenticación por clave, desde la propia consola crea `~/.ssh` en modo 700 y añade únicamente el contenido de aula.pub a `~/.ssh/authorized_keys` en modo 600. Nunca copies la clave privada al servidor remoto.

## Práctica 2 · DNS real y DHCP simulado

En una terminal inicia un servidor DNS temporal con un único registro, sin reenviar consultas. El puerto alto permite trabajar sin privilegios.

~~~bash
dnsmasq --no-daemon --conf-file=/dev/null --no-resolv --no-hosts \
  --listen-address=127.0.0.1 --bind-interfaces --port=1053 \
  --address=/archivos.aula.test/192.0.2.10
~~~

En otra ejecuta `dig @127.0.0.1 -p 1053 archivos.aula.test A +short`. Debe devolver 192.0.2.10, una dirección de documentación. Detén dnsmasq con Ctrl+C. El registro no ha creado una máquina ni ha cambiado el resolvedor del sistema.

Diseña una red aislada 192.0.2.0/24 con puerta .1, servidor .10 y concesiones .100 a .150. Hay 51 direcciones dinámicas. Escribe el siguiente fragmento en `dhcp-aula.conf` y valida **únicamente** con `dnsmasq --test --conf-file=dhcp-aula.conf`. No inicies DHCP en la red real.

~~~ini
dhcp-range=192.0.2.100,192.0.2.150,255.255.255.0,12h
dhcp-option=option:router,192.0.2.1
dhcp-option=option:dns-server,192.0.2.10
~~~

El cliente espera DNS en el puerto estándar 53. El proceso de la práctica usaba 1053, por lo que este diseño requiere un servidor permanente en .10 antes de desplegarse.

## Práctica 3 · El mismo archivo mediante dos protocolos

Solo en la VM aislada, con rutas nuevas y `nfs-common` instalado. La exportación temporal se limita a loopback. Comprueba que NFS no está ya configurado para esa ruta.

~~~bash
sudo install -d -m 755 /srv/aula-lectura
echo catalogo | sudo tee /srv/aula-lectura/nota
sudo chmod 644 /srv/aula-lectura/nota
sudo systemctl start nfs-kernel-server
sudo exportfs -o ro,sync,root_squash 127.0.0.1:/srv/aula-lectura
m=$(mktemp -d)
sudo mount -t nfs -o ro,vers=3 127.0.0.1:/srv/aula-lectura "$m"
cat "$m/nota"
sudo umount "$m"
sudo exportfs -u 127.0.0.1:/srv/aula-lectura
~~~

Si la VM solo admite NFSv4, comprueba `cat /proc/fs/nfsd/versions` y usa el camino relativo a la raíz exportada v4. En NFS con AUTH_SYS deben coordinarse los identificadores numéricos. root_squash limita la identidad root remota.

En la VM guarda una copia de `/etc/samba/smb.conf`. Añade al final con `sudoedit /etc/samba/smb.conf` la siguiente sección, reemplazando alumno por tu usuario local.

~~~ini
[aula]
    path = /srv/aula-lectura
    read only = yes
    valid users = alumno
    hosts allow = 127.0.0.1
~~~

~~~bash
sudo testparm -s
sudo smbpasswd -a "$USER"
sudo systemctl restart smbd
smbclient //127.0.0.1/aula -U "$USER" -c 'ls; get nota -'
~~~

Debes leer catalogo por ambos caminos. Samba comprueba sus reglas y también necesita permiso Unix. **Reto resuelto.** Si SMB permite iniciar sesión pero deniega una lectura, verifica primero la identidad local, después el recorrido de directorios y finalmente las reglas del recurso. Entrega las evidencias sin contraseñas y revierte la VM.

---

[← Anterior](12-docker.md) · [Índice](README.md) · [Siguiente →](14-nube.md)
