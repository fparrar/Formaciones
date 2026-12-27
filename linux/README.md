# Administración de Linux · Del primer arranque a la automatización

[Formaciones Fran](../README.md) · 17 capítulos · 72 horas orientativas más 6 de proyecto · Nivel inicial a intermedio con ampliaciones avanzadas

Aprenderás a instalar un servidor, publicar una aplicación, descubrir por qué falla y recuperarla de forma repetible. El hilo conductor es una web pequeña. Su sencillez permite distinguir los problemas del sistema, de la red y del contenido.

**[Empezar por la instalación](01-instalacion.md)** · [Proyecto y rúbrica](proyecto.md) · [Ejercicios breves de DevOps](../devops/administracion-linux.md)

## Antes de empezar

Prepara una máquina virtual Ubuntu Server 24.04 LTS con consola, red NAT, 2 CPU, 4 GiB de RAM y 32 GiB de disco. Para Kubernetes reserva más memoria si la tienes. En el anfitrión necesitas un hipervisor y espacio para las instantáneas. Las prácticas habituales no requieren contratar servicios. El despliegue en proveedores reales es opcional.

- Completa el capítulo 1 y guarda una instantánea. En la VM prepara las herramientas comunes con `sudo apt-get update` y `sudo apt-get install curl python3 nano procps iproute2 util-linux ca-certificates`.
- Abre Bash como usuario normal. Ejecuta los bloques de un capítulo en orden y en la misma terminal salvo indicación contraria. Las variables temporales se pierden al cerrarla. Si un resultado difiere del previsto, para y revisa la causa.
- Crea una instantánea antes de modificar cuentas, montajes o servicios. Usa una VM desechable y datos inventados. No reutilices puertos, usuarios o rutas de otras aplicaciones. En WSL puedes empezar por los capítulos 2, 8 y 10. Las prácticas de arranque, redes y servicios se diseñaron para una VM completa.
- En cada sesión anota tu predicción, ejecuta la práctica y compara el resultado con la solución. Repite el reto sin mirar los pasos. Guarda las evidencias fuera de la VM antes de revertirla.

## Itinerario

| N.º | Capítulo | Horas | Qué demostrarás |
|---:|---|---:|---|
| 1 | [Instalar Linux y entender el arranque](01-instalacion.md) | 3 | Una VM que arranca sin la ISO |
| 2 | [Shell, rutas y sistema de archivos](02-shell.md) | 4 | Un informe de registros y la diferencia entre enlaces |
| 3 | [Paquetes, dependencias y actualizaciones](03-paquetes.md) | 3 | Un plan de instalación y retirada |
| 4 | [Usuarios, grupos y permisos efectivos](04-permisos.md) | 4 | Acceso compartido con permisos mínimos |
| 5 | [Procesos, señales y servicios con systemd](05-procesos.md) | 4 | Un servicio recuperado después de un fallo |
| 6 | [Discos, sistemas de archivos y LVM](06-almacenamiento.md) | 5 | Un montaje reversible y un cálculo de capacidad |
| 7 | [Redes y diagnóstico por capas](07-redes.md) | 4 | La diferencia entre rechazo y error HTTP |
| 8 | [Bash para tareas de administración](08-bash.md) | 5 | Una alerta con códigos de salida |
| 9 | [Seguridad del sistema y mínimo privilegio](09-seguridad.md) | 4 | Una auditoría de permisos y filtrado |
| 10 | [Copias, recuperación y diagnóstico](10-recuperacion.md) | 5 | Una restauración comprobada y cronometrada |
| 11 | [Virtualización, KVM y cloud-init](11-virtualizacion.md) | 4 | Un huésped aislado y su configuración inicial |
| 12 | [Contenedores, imágenes y persistencia con Docker](12-docker.md) | 4 | Datos persistentes al reemplazar una instancia |
| 13 | [Servicios de red: SSH, DNS, DHCP, NFS y Samba](13-servidores.md) | 6 | Acceso remoto y recursos de red controlados |
| 14 | [Arquitectura de nube y responsabilidad operativa](14-nube.md) | 3 | Un diseño con coste y tolerancia a fallos |
| 15 | [Desplegar una máquina Linux en AWS y Azure](15-aws-azure.md) | 4 | Una misma aplicación para dos proveedores |
| 16 | [Kubernetes: despliegue, servicio y reversión](16-kubernetes.md) | 5 | Sustitución de réplicas y reversión |
| 17 | [Ansible e infraestructura reproducible](17-ansible.md) | 5 | Una segunda ejecución sin cambios |

## Archivos de prácticas

Copia cada archivo en una carpeta nueva de la VM, lee su contenido y sigue el capítulo correspondiente.

- **8 y 11.** [Alerta de espacio](laboratorios/espacio.sh) y [primer arranque](laboratorios/usuario.yaml).
- **12 y 13.** [Dockerfile](laboratorios/Dockerfile) y [diseño DHCP para validar sin iniciar el servicio](laboratorios/dhcp-aula.conf).
- **15 y 17.** [Configuración cloud](laboratorios/aula.yaml), [inventario local](laboratorios/inventario.ini) y [playbook](laboratorios/sitio.yml).
- **Proyecto.** [Comprobador de aceptación](laboratorios/comprobar.sh).

## Plan de estudio y autoevaluación

| Etapa | Horas | Criterio para avanzar |
|---|---:|---|
| 1–5 · Fundamentos | 18 | Puedes justificar qué identidad ejecuta un servicio y dónde falla |
| 6–10 · Operación | 23 | Puedes distinguir un problema de capacidad de uno de red y restaurar contenido |
| 11–13 · Servidores | 14 | Puedes explicar qué aísla cada entorno y qué persiste |
| 14–17 · Infraestructura | 17 | Puedes presupuestar, desplegar, revertir y automatizar |
| Proyecto | 6 | Puedes recuperar el servicio y demostrarlo con pruebas |

Como plantilla de trabajo utiliza una fila por incidencia.

| Hora | Síntoma | Hipótesis | Prueba y resultado | Acción | Verificación |
|---|---|---|---|---|---|
| 10:15 | HTTP 404 | Falta el índice | La escucha existe y falta index.html | Restaurar la copia | 200 y versión esperada |

**Referencia bibliográfica.** La selección de temas sigue los 17 capítulos de *Mastering Linux Administration*, 2.ª edición, Alexandru Calcatinge y Julian Balog, Packt, 2024. Las explicaciones, prácticas y evaluación de esta ruta son independientes. No se necesita el libro para seguir el curso.
