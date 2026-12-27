# 3. Paquetes, dependencias y actualizaciones

[← Anterior](02-shell.md) · [Índice](README.md) · [Siguiente →](04-permisos.md) · 3 h

**Meta.** Justificar una instalación y documentar su impacto antes de modificar el equipo.

## Del repositorio al ejecutable

Un repositorio publica índices que describen versiones, arquitecturas y dependencias. APT verifica los metadatos firmados y usa las sumas de los paquetes para comprobar las descargas. La firma vincula el origen con una clave de confianza. Aun así, debes decidir si confías en ese proveedor. Un paquete puede ejecutar scripts con privilegios durante su instalación.

`dpkg` gestiona la base local de paquetes DEB. APT calcula qué conjunto de paquetes satisface una petición y obtiene las dependencias. `apt update` actualiza índices. `apt upgrade` aplica actualizaciones. `apt-cache policy` explica qué versión elegiría el sistema. En Fedora, las equivalencias habituales son `dnf info`, `dnf install` y `rpm -qf` para identificar al propietario de una ruta.

## Laboratorio · Instalar tree de forma controlada

En la VM con acceso a Internet, registra primero si la herramienta ya existía.

~~~bash
dpkg-query -W -f='${Status}\n' tree 2>/dev/null || echo 'Sin registro previo'
sudo apt-get update
apt-cache policy tree
apt-cache depends tree
apt-get -s install tree
~~~

Lee las líneas de paquetes nuevos, actualizados y eliminados. Si propone eliminar un componente esencial, para y revisa los repositorios. Con un plan aceptable, continúa.

~~~bash
sudo apt-get install tree
command -v tree
dpkg-query -S /usr/bin/tree
dpkg-query -L tree | head
tree -L 1 /etc | head
tail -n 12 /var/log/apt/history.log
~~~

`-L 1` limita la profundidad. El binario debe pertenecer a tree. Si lo añadiste exclusivamente para esta prueba, simula `apt-get -s remove tree` y después usa `sudo apt-get remove tree`. No retires un paquete que ya utilizaba la máquina. `purge` elimina además configuración gestionada por el paquete. Revisa antes de aceptar cualquier retirada automática de dependencias.

## Reto resuelto

**¿Por qué hay candidato pero falla la descarga con 404?** Un índice local antiguo puede señalar una versión retirada. Actualiza índices y vuelve a comprobar el candidato. Ante errores de firma verifica hora, origen y clave del repositorio. No desactives la verificación. Si APT está ocupado, identifica la actualización en curso y espera a que termine.

**Ampliación.** Ejecuta `apt-get -s install ubuntu-desktop`. Compara el número de incorporaciones con tree. Un metapaquete puede ocupar muy poco y arrastrar un escritorio completo. Entrega la versión candidata, el origen, tres dependencias o componentes del plan y tu decisión de reversión.

---

[← Anterior](02-shell.md) · [Índice](README.md) · [Siguiente →](04-permisos.md)
