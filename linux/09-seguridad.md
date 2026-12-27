# 9. Seguridad del sistema y mínimo privilegio

[← Anterior](08-bash.md) · [Índice](README.md) · [Siguiente →](10-recuperacion.md) · 4 h

**Meta.** Demostrar que una aplicación puede leer su configuración sin tener permiso para modificarla.

## Capas que intervienen

Autenticar establece una identidad. Autorizar determina las acciones permitidas. Los permisos Unix y las ACL limitan acceso a objetos. Un control de acceso obligatorio puede añadir restricciones incluso si los bits tradicionales permiten la operación. AppArmor asocia perfiles con programas y rutas. SELinux toma decisiones usando etiquetas de sujetos y objetos y reglas de política. En modo de observación se registran acciones que una política aplicada podría bloquear.

Un cortafuegos decide qué paquetes pasan según interfaz, origen, destino, protocolo y estado de conexión. Una regla permisiva no crea una escucha. Ligar una aplicación a 127.0.0.1 limita su alcance incluso antes de filtrar. Un servicio debe usar una cuenta con los permisos mínimos y publicar únicamente los puertos necesarios.

## Laboratorio · Separar al editor del lector

En una VM limpia comprueba que no existe `/etc/aula-curso`. Usaremos una identidad sin privilegios para representar al lector, con un archivo sin secretos.

~~~bash
sudo install -d -o root -g root -m 755 /etc/aula-curso
echo 'modo=prueba' | sudo tee /etc/aula-curso/web.conf
sudo chmod 644 /etc/aula-curso/web.conf
sudo -u nobody cat /etc/aula-curso/web.conf
sudo -u nobody test -w /etc/aula-curso/web.conf
echo "$?"
sudo -u nobody test -w /etc/aula-curso
echo "$?"
~~~

Se espera lectura correcta y dos estados 1. Proteger solo el archivo deja abierta la sustitución si el directorio permite eliminar y crear entradas. Para una configuración confidencial usa un grupo específico y modo 0640 con acceso de recorrido limitado.

## Auditoría sin perder la consola

~~~bash
ss -lnt
sudo aa-status
sudo ufw status verbose
sudo ufw --dry-run allow in on lo to any port 18081 proto tcp
sudo journalctl -k -b --no-pager | grep -i 'apparmor.*denied' | tail
~~~

Instala `apparmor-utils` y `ufw` si faltan en la VM. La simulación no aplica reglas. Una búsqueda vacía solo indica ausencia de coincidencias en esa vista. En sistemas SELinux usa `getenforce` y `ls -Z` para observar modo y contexto. Ante una denegación comprueba programa, acción, hora, objeto y perfil antes de proponer una excepción.

**Reto.** La cuenta puede leer por consola, pero el servicio no puede. Comprueba con `systemctl show nombre.service -p User -p Group -p ProtectHome` la identidad y el aislamiento de la unidad. Revisa cada directorio con namei y busca denegaciones. No resuelvas la incidencia dando permisos universales o desactivando la política. Entrega una matriz con acción, identidad, resultado y evidencia. Restaura la instantánea.

---

[← Anterior](08-bash.md) · [Índice](README.md) · [Siguiente →](10-recuperacion.md)
