# 4. Usuarios, grupos y permisos efectivos

[← Anterior](03-paquetes.md) · [Índice](README.md) · [Siguiente →](05-procesos.md) · 4 h

**Meta.** Conseguir que dos personas editen un proyecto sin dar acceso al resto de usuarios ordinarios.

## Identidad y autorización

El sistema identifica a los usuarios por UID y a los grupos por GID. Los nombres los resuelve mediante fuentes locales o servicios de directorio. `getent passwd alumno` consulta la identidad y `id` muestra los grupos de la sesión. Cambiar la pertenencia a un grupo no actualiza procesos que ya están ejecutándose.

En los permisos tradicionales se aplica una sola clase: propietario si coincide el UID, grupo si coincide alguno de los grupos y otros en los demás casos. Cada tríada suma lectura (4), escritura (2) y ejecución (1). En un directorio, leer permite listar nombres, ejecutar permite atravesar la ruta y escribir junto con ejecutar permite crear o retirar entradas. Borrar un nombre depende sobre todo del directorio padre.

Una máscara de creación retira bits del modo solicitado. Si una aplicación pide 0666 y la máscara es 0007, queda 0660. El bit setgid en un directorio hace que sus descendientes hereden el grupo. La máscara sigue controlando la escritura.

## Laboratorio · Carpeta editorial

Usa una VM desechable y toma una instantánea. Comprueba con `getent group aulaedit`, `getent passwd aulauno`, `getent passwd aulados` y `ls -ld /srv/aulaedit` que los nombres no existen. Si alguno existe, usa una VM limpia.

~~~bash
sudo groupadd aulaedit
sudo useradd -M -s /usr/sbin/nologin -G aulaedit aulauno
sudo useradd -M -s /usr/sbin/nologin -G aulaedit aulados
sudo install -d -o root -g aulaedit -m 2770 /srv/aulaedit
sudo -u aulauno sh -c 'umask 0007; echo inicio > /srv/aulaedit/nota'
sudo -u aulados sh -c 'echo revision >> /srv/aulaedit/nota'
stat -c '%U %G %a %n' /srv/aulaedit /srv/aulaedit/nota
sudo -u nobody cat /srv/aulaedit/nota
~~~

La última orden **debe fallar**. Espera grupo aulaedit y modo 660 en la nota en una VM sin ACL predeterminadas. `nologin` impide iniciar una sesión normal. El administrador sí puede lanzar una orden con esa identidad. Usa `sudo cat /srv/aulaedit/nota` para comprobar las dos líneas.

## Diagnóstico y solución

Quita temporalmente la escritura al grupo con `sudo chmod g-w /srv/aulaedit/nota`. Repite el segundo añadido. ¿Por qué puede leer la nota pero no añadir texto? `namei -l /srv/aulaedit/nota` muestra cada componente. La ruta permite pasar, pero la clase de grupo del archivo solo permite leer. Corrige con `sudo chmod g+w /srv/aulaedit/nota`. Si aparece un signo + en `ls -l`, revisa las ACL con `getfacl` y su máscara efectiva.

**Entrega.** Tabla con las tres identidades, lectura y escritura observadas. Restaura la instantánea para retirar cuentas y datos de prueba.

---

[← Anterior](03-paquetes.md) · [Índice](README.md) · [Siguiente →](05-procesos.md)
