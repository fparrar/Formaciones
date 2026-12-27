# 11. Virtualización, KVM y cloud-init

[← Anterior](10-recuperacion.md) · [Índice](README.md) · [Siguiente →](12-docker.md) · 4 h

**Meta.** Crear y reconocer una máquina aislada y preparar su primer arranque de forma repetible.

## Qué virtualiza cada pieza

El huésped arranca su propio núcleo. KVM proporciona aceleración mediante el núcleo Linux y las extensiones del procesador. QEMU ofrece el modelo de máquina y los dispositivos. libvirt gestiona definiciones, redes y almacenamiento. Virtio permite que el huésped utilice controladores adaptados a la virtualización. Una imagen qcow2 puede crecer bajo demanda, aunque el huésped vea toda la capacidad virtual.

NAT permite normalmente conexiones salientes sin publicar servicios del huésped. Un puente conecta la VM a la red de nivel 2 y puede exponerla a otros equipos. Para este curso basta NAT. Una red interna entre dos VM sirve para probar servicios sin intervenir en la red doméstica.

## Laboratorio A · Inspección y arranque

~~~bash
systemd-detect-virt
lscpu | grep -Ei 'virtualization|hypervisor|virtualizaci'
test -c /dev/kvm && echo 'Dispositivo KVM presente'
~~~

Si estás en una VM sin virtualización anidada, utiliza el hipervisor del capítulo 1. Apaga la VM base, crea un clon completo y genera otra MAC. Arráncalo separado de la original, cambia su nombre con `sudo hostnamectl set-hostname aula-dos` y verifica `hostnamectl` e `ip -br a`. No conectes simultáneamente clones con claves de host duplicadas. Para dos servidores permanentes utiliza instalaciones independientes.

En un anfitrión Ubuntu de laboratorio con KVM, instala `qemu-kvm libvirt-daemon-system virtinst` mediante APT. Comprueba que la red default está activa y que el nombre aula-kvm está libre. Guarda la ISO verificada en la ruta indicada.

~~~bash
sudo virsh net-list --all
sudo virsh list --all
sudo virt-install --name aula-kvm --memory 3072 --vcpus 2 \
  --disk size=24,format=qcow2 --network network=default \
  --os-variant generic --cdrom /var/lib/libvirt/images/aula.iso \
  --graphics spice --noautoconsole
~~~

Abre la consola gráfica desde virt-manager y completa la instalación. Comprueba `sudo virsh domblklist aula-kvm`, `sudo virsh domiflist aula-kvm` y apaga con `sudo virsh shutdown aula-kvm`. No retires imágenes sin comprobar primero qué máquina las utiliza.

## Laboratorio B · Preparar el primer inicio

cloud-init recibe metadatos de instancia y datos de usuario. En una imagen preparada, algunos módulos se ejecutan una sola vez por identidad de instancia. Crea `usuario.yaml` con este contenido.

~~~yaml
#cloud-config
hostname: aula-nueva
write_files:
  - path: /etc/aula-version
    owner: root:root
    permissions: '0644'
    content: |
      version=1
~~~

Con cloud-init instalado, valida mediante `cloud-init schema --config-file usuario.yaml`. Para probarlo en una imagen cloud nueva, pasa el archivo como datos de usuario al crear la instancia. Espera con `cloud-init status --wait` y comprueba `cat /etc/aula-version`. Validar sintaxis no confirma que el proveedor haya entregado los datos.

**Reto resuelto.** Modificar el YAML y reiniciar la misma VM puede conservar version=1 porque ya se ejecutó el módulo inicial. Usa una instancia nueva para probar el arranque y gestión de configuración para cambios posteriores. Entrega modelo de red, capacidad virtual, identidad y evidencia de la ruta elegida.

## Ampliación práctica · Arrancar una imagen cloud sin proveedor

En un anfitrión KVM con red default activa instala los paquetes `cloud-image-utils` y `qemu-utils`. Descarga una [imagen Ubuntu cloud de Noble](https://cloud-images.ubuntu.com/noble/current/) para tu arquitectura y verifica su suma con el manifiesto. En un directorio nuevo coloca la imagen con el nombre `base.img` y el YAML elegido como `usuario.yaml`. Usa una clave pública propia que tenga su privada protegida. Los comandos presuponen una imagen qcow2 y un archivo YAML del curso sin una clave ssh_authorized_keys previa.

~~~bash
qemu-img info base.img
test -s "$HOME/.ssh/id_ed25519.pub" && {
  cp usuario.yaml inicio.yaml
  printf '\nssh_authorized_keys:\n  - %s\n' "$(cat "$HOME/.ssh/id_ed25519.pub")" >> inicio.yaml
}
cloud-init schema --config-file inicio.yaml
printf 'instance-id: aula-001\nlocal-hostname: aula-cloud\n' > meta.yaml
cloud-localds semilla.iso inicio.yaml meta.yaml
~~~

Con el nombre aula-nube libre y sin archivos previos del mismo nombre en el almacén, prepara una copia independiente. Comprueba espacio y formato antes de seguir.

~~~bash
sudo qemu-img convert -O qcow2 base.img /var/lib/libvirt/images/aula-nube.qcow2
sudo qemu-img resize /var/lib/libvirt/images/aula-nube.qcow2 12G
sudo install -m 644 semilla.iso /var/lib/libvirt/images/aula-semilla.iso
sudo virt-install --name aula-nube --import --memory 2048 --vcpus 2 \
  --disk path=/var/lib/libvirt/images/aula-nube.qcow2,format=qcow2 \
  --disk path=/var/lib/libvirt/images/aula-semilla.iso,device=cdrom \
  --network network=default --os-variant generic --noautoconsole
sudo virsh domifaddr aula-nube
~~~

Espera la concesión DHCP. Verifica la huella de host desde la consola del hipervisor y entra con `ssh ubuntu@DIRECCION`. Si falta la clave local, genera un par dedicado siguiendo el capítulo 13 antes de construir la semilla. Apaga el huésped cuando acabes. Para repetir con otros datos recrea el huésped con nombres de archivos nuevos y otro instance-id.

---

[← Anterior](10-recuperacion.md) · [Índice](README.md) · [Siguiente →](12-docker.md)
