# 14. Arquitectura de nube y responsabilidad operativa

[← Anterior](13-servidores.md) · [Índice](README.md) · [Siguiente →](15-aws-azure.md) · 3 h

**Meta.** Elegir un modelo de alojamiento y calcular su coste y su impacto ante fallos antes de contratarlo.

## Tres maneras de servir una aplicación

En infraestructura como servicio (IaaS) alquilas cómputo, red y discos. El proveedor mantiene la infraestructura física. Tú gestionas el sistema invitado, los parches, las aplicaciones y los accesos. En una plataforma gestionada (PaaS) entregas código o un artefacto compatible y delegas más tareas del entorno de ejecución. En una plataforma de contenedores (CaaS) entregas imágenes y defines cómo deben ejecutarse. El reparto concreto depende del servicio contratado.

Una región agrupa infraestructura en una zona geográfica. Las zonas de disponibilidad separan dominios de fallo dentro de una región. Dos procesos en una VM toleran la caída de un proceso, pero comparten núcleo y máquina. Dos VM en la misma zona todavía comparten el riesgo de perder esa zona. Una segunda réplica no protege de una orden que borra datos en ambas.

## Taller · Presupuesto reproducible sin cuenta

Un servicio entrega archivos estáticos desde dos instancias. Cada una opera 730 horas al mes. El precio ficticio es 0,025 euros por hora e instancia. Cada disco de 20 GiB cuesta 0,10 euros por GiB al mes. El tráfico facturable suma 80 GiB a 0,08 euros. Hay un balanceador de 12 euros mensuales.

~~~bash
python3 - <<'PY'
from decimal import Decimal as D
for n in (1, 2, 3):
    cpu = n * 730 * D("0.025")
    disco = n * 20 * D("0.10")
    red = 80 * D("0.08")
    total = cpu + disco + red + 12
    print(n, f"{total:.2f} EUR")
PY
~~~

Una instancia cuesta 38,65 €, dos 58,90 € y tres 79,15 € con estas hipótesis. Mantener el balanceador en los tres casos permite aislar el coste marginal de cada máquina. El ejemplo excluye impuestos, registros, copias, direcciones y soporte. No es una tarifa comercial.

## Taller · Diseñar para un fallo

Dibuja cliente → balanceador → dos instancias en zonas distintas → almacenamiento persistente. El balanceador comprueba `/estado`. Decide qué ocurre si una instancia arranca pero no tiene los archivos, si se pierde una zona y si se publica una versión defectuosa en ambas.

**Solución razonada.** Haz que la comprobación valide una versión disponible. Retira del tráfico la instancia que falla y dimensiona la restante para aceptar la carga. Mantén artefactos versionados para revertir una publicación. Conserva una copia independiente de los datos. Si el almacenamiento es de una sola zona, el dibujo sigue teniendo un punto único de fallo.

**Entrega.** Tabla con responsable de parches, datos, accesos, registros y recuperación en dos modelos. Añade coste mensual, capacidad tras perder una zona y una razón para elegir una plataforma administrada o una VM.

---

[← Anterior](13-servidores.md) · [Índice](README.md) · [Siguiente →](15-aws-azure.md)
