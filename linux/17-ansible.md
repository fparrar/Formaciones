# 17. Ansible e infraestructura reproducible

[← Anterior](16-kubernetes.md) · [Índice](README.md) · [Proyecto final →](proyecto.md) · 5 h

**Meta.** Aplicar una configuración, medir la segunda ejecución y corregir una desviación sin sobrescribir datos ajenos.

## Del procedimiento al estado

El nodo de control lee un inventario de destinos. Un play elige un grupo, resuelve variables y ejecuta tareas en orden. Cada módulo informa de éxito, fallo y cambio. En sistemas Linux remotos se usa normalmente SSH y Python. La conexión local permite aprender el mismo modelo sin activar acceso remoto.

La idempotencia significa que repetir una operación sobre el estado deseado conserva ese estado. Una orden que añade una línea en cada ejecución rompe esta propiedad. El módulo copy puede comparar el contenido y actuar únicamente cuando difiere. Un handler agrupa reacciones a cambios y normalmente se ejecuta al final del play. Así varias modificaciones pueden solicitar un único reinicio.

## Laboratorio · Corregir una desviación

En la VM instala `ansible-core` con APT y verifica `ansible-playbook --version`. Usa una carpeta nueva con permisos privados. El inventario define un solo destino local y no se eleva privilegio.

~~~bash
d=$(mktemp -d)
cd "$d"
printf '[laboratorio]\naula ansible_connection=local\n' > inventario.ini
ansible -i inventario.ini laboratorio -m ansible.builtin.ping
~~~

La respuesta pong verifica la ejecución del módulo, no el protocolo ICMP. Guarda lo siguiente como `sitio.yml` en el mismo directorio.

~~~yaml
---
- name: Mantener la portada local
  hosts: laboratorio
  gather_facts: false
  vars:
    destino: "{{ playbook_dir }}/web"
    version: "1"
  tasks:
    - name: Preparar el directorio
      ansible.builtin.file:
        path: "{{ destino }}"
        state: directory
        mode: "0750"

    - name: Publicar el contenido
      ansible.builtin.copy:
        dest: "{{ destino }}/index.html"
        content: "aula-v{{ version }}\n"
        mode: "0640"
      notify: Registrar cambio

    - name: Leer la portada
      ansible.builtin.slurp:
        src: "{{ destino }}/index.html"
      register: portada

    - name: Comprobar la version aplicada
      ansible.builtin.assert:
        that:
          - (portada.content | b64decode | trim) == ('aula-v' ~ version)
      when: not ansible_check_mode

  handlers:
    - name: Registrar cambio
      ansible.builtin.debug:
        msg: "Se ha actualizado la portada"
~~~

~~~bash
aplicar() { ansible-playbook -i inventario.ini sitio.yml "$@"; }
aplicar --syntax-check
aplicar
aplicar
echo manual > web/index.html
aplicar --check --diff
cat web/index.html
aplicar
cat web/index.html
aplicar
~~~

En la primera ejecución se crean directorio y archivo. En la segunda espera changed=0 y failed=0. La simulación tras el cambio manual debe mostrar la diferencia y dejar manual intacto. La ejecución real recupera aula-v1. La última vuelve a changed=0. No uses diff con secretos. La simulación se hace sobre un destino ya creado porque una tarea simulada no deja necesariamente archivos para las siguientes.

## Reto resuelto

Ejecuta `aplicar -e version=2` dos veces. La primera cambia el archivo y activa el handler. La segunda no. Si vuelves a ejecutar sin la variable externa se recupera el valor 1 del play. Para hacer permanente la versión 2 debes cambiar la fuente declarada, conservarla en control de versiones y revisar la diferencia.

**Entrega.** Tabla con los recuentos changed y failed, la diferencia prevista y el contenido tras reparar. Para ampliar a otra VM, crea un grupo distinto con su dirección privada y usuario, comprueba la huella SSH, usa `--list-hosts` y limita la primera prueba con `--limit`. Sustituye la ruta local del ejemplo por una ruta autorizada en el destino.

[Ampliación sobre simulación y diferencias](https://docs.ansible.com/ansible/latest/playbook_guide/playbooks_checkmode.html).

---

[← Anterior](16-kubernetes.md) · [Índice](README.md) · [Proyecto final →](proyecto.md)
