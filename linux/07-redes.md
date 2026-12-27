# 7. Redes y diagnóstico por capas

[← Anterior](06-almacenamiento.md) · [Índice](README.md) · [Siguiente →](08-bash.md) · 4 h

**Meta.** Explicar por qué una aplicación puede funcionar desde el servidor y fallar desde otro equipo.

## De la URL al proceso

Una interfaz puede tener varias direcciones. En 192.0.2.34/24 los primeros 24 bits identifican la red 192.0.2.0. Para llegar a 192.0.2.50 se usa normalmente el enlace local. Para otra red se consulta la ruta más específica disponible y, en su defecto, la predeterminada. El núcleo usa vecinos para traducir el siguiente salto a una dirección de enlace.

DNS asocia nombres con registros como A o AAAA. El sistema también puede consultar `/etc/hosts`. TCP establece una conexión antes de intercambiar bytes. UDP transporta datagramas sin ese establecimiento. Un puerto TCP y el mismo número UDP son puntos distintos. HTTP añade rutas, cabeceras y códigos sobre el transporte.

## Laboratorio · Resolver, conectar, preguntar

~~~bash
ip -br address
ip route
ip route get 192.0.2.10
getent ahostsv4 localhost
ss -ltn 'sport = :18082'
~~~

La consulta de ruta calcula la decisión local sin enviar tráfico al destino. Si 18082 está libre, en una terminal A inicia lo siguiente. El directorio solo contendrá datos del curso.

~~~bash
d=$(mktemp -d)
echo listo > "$d/estado"
python3 -m http.server 18082 --bind 127.0.0.1 --directory "$d"
~~~

En otra terminal B de la misma VM:

~~~bash
ss -ltnp 'sport = :18082'
curl --noproxy '*' -i http://127.0.0.1:18082/estado
curl --noproxy '*' -i http://127.0.0.1:18082/ausente
curl --noproxy '*' --resolve aula.test:18082:127.0.0.1 http://aula.test:18082/estado
~~~

`--resolve` proporciona a curl una asociación temporal para ese host y puerto. Conserva el nombre HTTP y evita modificar DNS. Debes observar 200, 404 y el cuerpo listo. Detén A con Ctrl+C y repite la primera petición. Sin escucha local se espera un rechazo inmediato.

## Resolver la incidencia

| Observación | Qué demuestra | Siguiente comprobación |
|---|---|---|
| El nombre no resuelve | La aplicación no obtuvo una dirección | Compara getent y la prueba con --resolve |
| Conexión rechazada | Hubo una respuesta de rechazo | Comprueba escucha, dirección y reglas de rechazo |
| Tiempo agotado | No hubo respuesta a tiempo | Revisa rutas, filtrado y carga sin dar por cierta una causa |
| HTTP 404 | Respondió un servidor HTTP | Revisa host, ruta y raíz publicada |

**Reto.** Una compañera introduce 127.0.0.1 en otra VM. ¿Qué servidor consulta? El de su propia VM. Aunque usara la dirección correcta, una escucha ligada a loopback no acepta conexiones por la interfaz privada. Entrega las cuatro observaciones y explica por qué un ping correcto no prueba la salud HTTP.

---

[← Anterior](06-almacenamiento.md) · [Índice](README.md) · [Siguiente →](08-bash.md)
