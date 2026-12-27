# 12. Contenedores, imágenes y persistencia con Docker

[← Anterior](11-virtualizacion.md) · [Índice](README.md) · [Siguiente →](13-servidores.md) · 4 h

**Meta.** Reconstruir un servicio y predecir qué contenido sobrevivirá al reemplazarlo.

## Aislamiento y ciclo de vida

Un contenedor es un conjunto de procesos aislados que comparten el núcleo del anfitrión Linux. Los espacios de nombres separan vistas de procesos, montajes y red. Los grupos de control permiten limitar recursos. Una imagen aporta capas de solo lectura y una configuración de arranque. Cada contenedor añade una capa propia de escritura, que desaparece al eliminarlo.

Un montaje enlazado presenta una ruta del anfitrión dentro del contenedor. Un volumen administrado delega su ubicación en Docker. Ambos pueden sobrevivir al contenedor. Montar encima de una ruta de la imagen oculta su contenido previo. Una imagen etiquetada puede cambiar en una reconstrucción futura. Para repetir exactamente una entrega conserva también su digest.

## Laboratorio · Construir y sustituir

Usa una VM desechable con Docker operativo. En Ubuntu puedes instalar `docker.io` mediante APT y usar `sudo docker` para las órdenes del laboratorio si tu usuario no tiene acceso. Quien controla el daemon normalmente puede controlar el anfitrión. Comprueba `docker version`, que no exista el nombre aula-http y que el puerto 18083 esté libre.

~~~bash
d=$(mktemp -d)
cd "$d"
echo imagen-v1 > index.html
cat > Dockerfile <<'EOF'
FROM python:3.12-slim
WORKDIR /srv/web
COPY index.html .
USER 65534:65534
EXPOSE 8000
CMD ["python", "-m", "http.server", "8000", "--bind", "0.0.0.0"]
EOF
docker build -t aula-web:1 .
docker run -d --name aula-http --read-only -p 127.0.0.1:18083:8000 aula-web:1
docker ps --filter name=aula-http
~~~

Cuando arranque, ejecuta `curl -fsS http://127.0.0.1:18083/` y `docker logs aula-http`. Se espera imagen-v1. EXPOSE documenta el puerto. La opción -p realiza la publicación. Dentro del contenedor Python acepta conexiones por su interfaz virtual. Fuera solo se publica en loopback.

~~~bash
docker stop aula-http
docker rm aula-http
mkdir sitio
chmod 755 sitio
echo datos-v2 > sitio/index.html
chmod 644 sitio/index.html
docker run -d --name aula-http --read-only -p 127.0.0.1:18083:8000 \
  --mount "type=bind,src=$PWD/sitio,dst=/srv/web,readonly" aula-web:1
docker inspect -f '{{json .Mounts}}' aula-http
~~~

Vuelve a consultar la URL. Debe mostrar datos-v2. Cambia el archivo en el anfitrión y repite la petición. El montaje de solo lectura impide escribir desde el contenedor, mientras el anfitrión conserva su control.

**Reto resuelto.** Si aparece 403 o 404 inspecciona el montaje y comprueba lectura y recorrido con `docker exec aula-http ls -la /srv/web`. Si aparece rechazo, consulta `docker ps -a` y los registros. Retira solo la instancia creada con `docker stop aula-http && docker rm aula-http`. Repite el primer arranque sin montaje, confirma imagen-v1 y detén y elimina de nuevo la instancia. Entrega las tres respuestas y el motivo de cada cambio.

---

[← Anterior](11-virtualizacion.md) · [Índice](README.md) · [Siguiente →](13-servidores.md)
