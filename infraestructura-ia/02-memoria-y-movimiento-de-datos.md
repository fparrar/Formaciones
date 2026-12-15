# Módulo 2 · Memoria y movimiento de datos

[Índice del curso](curso-infraestructura-ia.md) · [Módulo 1 · Qué ocurre al ejecutar un LLM](01-que-ocurre-al-ejecutar-un-llm.md)

En el módulo anterior seguimos una petición a **Qwen3-8B-Base**. Sus pesos en **BF16** (*bfloat16*, un formato de coma flotante de 16 bits) ocupan unos **15,3 GiB**. Supón que el motor dispone de 24 GiB de memoria gráfica (VRAM). Puede dejar allí los pesos y, en este ejemplo con una sola petición corta, tiene margen para la caché y el espacio de trabajo. Si solo dispone de 12 GiB, los pesos por sí solos exceden la capacidad. Con el mismo modelo y el mismo texto, lo que cambia es **dónde residen los datos y qué camino recorren para llegar al procesador que los usa**. [Índice de pesos de Qwen3-8B-Base](https://huggingface.co/Qwen/Qwen3-8B-Base/blob/49e3418fbbbca6ecbdf9608b4d22e5a407081db4/model.safetensors.index.json)

## 1. Capacidad, latencia y ancho de banda

| Magnitud | Qué mide | Cómo aparece en el LLM |
|---|---|---|
| **Capacidad** | Cuántos bytes puede guardar una memoria. | Pesos, caché de claves y valores (KV) y espacio de trabajo que el motor puede tener allí a la vez. |
| **Latencia** | Cuánto tarda en completarse un acceso o en empezar a llegar una respuesta, según lo que se mida. | Una operación que necesita el resultado de la anterior puede quedarse esperando aunque el enlace esté casi vacío. |
| **Ancho de banda** | Cuántos bytes se pueden transportar por segundo. | Al leer bloques grandes de pesos, determina cuánto tarda en llegar el conjunto de datos a las unidades de cálculo. |

Una memoria puede tardar en responder a un acceso individual y aun así transferir muchos datos por segundo si atiende varias solicitudes en paralelo. A la inversa, una serie de accesos pequeños y dependientes entre sí puede aprovechar poco del ancho de banda anunciado. Por eso se mide cada magnitud con un patrón adecuado.

Para una copia sostenida, si lees 1,2 GB y escribes otros 1,2 GB en la misma memoria en 4 ms, el ancho de banda efectivo de la operación es **2,4 GB ÷ 0,004 s = 600 GB/s**. En una copia entre CPU y GPU se suele informar el volumen que cruza el enlace en el sentido medido. Al comparar dos cifras, identifica qué datos se contaron y en qué tramo. [Guía de buenas prácticas de CUDA 13.5, § 9.2](https://docs.nvidia.com/cuda/archive/13.5.0/cuda-c-best-practices-guide/index.html#bandwidth)

## 2. La jerarquía de memoria de una máquina

En un equipo con GPU dedicada, el arranque habitual lleva los archivos del modelo desde la unidad de estado sólido (**SSD**, *solid-state drive*) a la memoria principal del sistema (**RAM**, *random-access memory*). Desde ahí, el motor coloca parte o todo el modelo en la VRAM. El enlace **PCIe** (*PCI Express*) suele conectar el sistema con la GPU dedicada.

```mermaid
flowchart LR
    D["SSD<br/>Archivos del modelo"] -->|Carga inicial| R["RAM<br/>Memoria del sistema"]
    C["CPU<br/>Registros y cachés"] <-->|Canales de memoria| R
    R <-->|PCIe| V["VRAM<br/>Memoria dedicada de la GPU"]
    V <-->|Bus de memoria de la GPU| G["GPU<br/>Cachés y unidades de cálculo"]
```

Dentro de un procesador, los **registros** guardan los operandos inmediatos de sus instrucciones. Las **cachés** conservan bloques que pueden volver a usarse. Los niveles más próximos al cálculo suelen ser más pequeños y rápidos. En una GPU, si varias operaciones reutilizan un bloque de pesos que sigue en caché, evitan otra lectura desde VRAM. Los pesos completos viven en un nivel de mayor capacidad y se trabajan por bloques.

En inferencia conviene seguir tres grupos de datos. Los **pesos** suelen mantenerse en la memoria elegida durante muchas peticiones. La **caché KV** conserva datos de atención que harán falta en el siguiente paso de cada secuencia. Las **activaciones** son resultados intermedios que una operación pasa a la siguiente. Algunas pueden quedar cerca del cálculo si se consumen enseguida. Otras se escriben en memoria y se vuelven a leer. Con el modelo cargado, esas lecturas y escrituras se repiten mientras se genera texto.

La comparación importante es el **tramo**. El bus entre la VRAM y el chip de la GPU tiene su propio ancho de banda. La vía entre la RAM y la GPU tiene otro. La carga inicial desde el SSD tiene un tercero. La primera petición puede tardar más si incluye cargar el modelo. Para medir ese efecto, compara un arranque en frío con una petición al mismo motor cuando los pesos ya están residentes. [Guía de buenas prácticas de CUDA 13.5, § 10](https://docs.nvidia.com/cuda/archive/13.5.0/cuda-c-best-practices-guide/index.html#memory-optimizations)

## 3. Buses y canales. De dónde salen los GB/s

El **bus de memoria** es la interfaz física por la que circulan datos entre el controlador y los chips de memoria. El ancho del bus indica cuántas líneas de datos trabajan en paralelo. Los **canales** permiten al controlador realizar transferencias simultáneas. A igual velocidad por línea, añadir canales activos o ensanchar la interfaz aumenta el caudal teórico.

Considera un controlador con dos canales efectivos de 64 bits, ambos poblados y funcionando con **DDR5-5600**. DDR viene de *double data rate*, doble tasa de datos. La cifra 5600 expresa millones de transferencias por segundo (**MT/s**), con el doble envío ya incluido. Cada canal mueve 64 bits de datos, 8 bytes, por transferencia. El cálculo es **2 × 8 bytes × 5.600 millones de transferencias/s = 89,6 GB/s teóricos**. En un módulo DDR5, esos 64 bits de datos se organizan en dos subcanales de 32 bits. Se cuentan una sola vez. [Micron, topología DDR5 y ancho de canal](https://my.micron.com/content/dam/micron/global/public/documents/products/technical-marketing-brief/lp-in-data-center-technical-brief.pdf#page=3), [Micron, subcanales de DDR5](https://jp.micron.com/content/dam/micron/global/public/products/white-paper/ddr5-more-than-a-generational-update-wp.pdf#page=4)

**GDDR** (*graphics double data rate*) usa chips de memoria alrededor de la GPU. El caudal agregado viene de combinar líneas en paralelo con una tasa alta por línea. **HBM** (*high-bandwidth memory*) apila chips de memoria y los sitúa cerca del procesador dentro de su encapsulado. Así puede usar una interfaz muy ancha por pila. Ambas se usan como memoria local de la GPU. Estas cuatro fichas sirven para ver cómo se expresan la capacidad y el ancho de banda en equipos reales.

| Memoria | Ejemplo documentado | Capacidad y pico de memoria local, según fabricante |
|---|---|---:|
| GDDR6 | RTX 6000 Ada | 48 GB y 960 GB/s. [Ficha técnica](https://www.nvidia.com/content/dam/en-zz/Solutions/design-visualization/rtx-6000/proviz-print-rtx6000-datasheet-web-2504660.pdf#page=2) |
| GDDR7 | RTX PRO 6000 Blackwell Workstation Edition | 96 GB y 1.792 GB/s. [Ficha técnica](https://www.nvidia.com/content/dam/en-zz/Solutions/data-center/rtx-pro-6000-blackwell-workstation-edition/workstation-blackwell-rtx-pro-6000-workstation-edition-nvidia-us-3519208-web.pdf#page=3) |
| HBM3 | H100 SXM de 80 GB | 80 GB y aproximadamente 3,35 TB/s. [Guía de referencia de NVIDIA](https://docs.nvidia.com/gh200-superchip-benchmark-guide.pdf#page=7) |
| HBM3e | H200 de 141 GB | 141 GB y 4,8 TB/s. [Especificaciones de NVIDIA](https://www.nvidia.com/en-us/data-center/h200/) |

En la ficha GDDR7, la interfaz de 512 bits y la tasa de 28 gigabits/s por línea dan **512 × 28 ÷ 8 = 1.792 GB/s**. En HBM también importa cuántas pilas conecta el chip. Como referencia de evolución, Micron documentó en junio de 2025 una interfaz HBM4 de 2.048 bits y más de 2 TB/s **por pila**. Para comparar con la tabla hace falta conocer el número de pilas del acelerador. [NVIDIA, arquitectura RTX Blackwell, p. 12](https://www.nvidia.com/content/dam/en-zz/Solutions/design-visualization/quadro-product-literature/NVIDIA-RTX-Blackwell-PRO-GPU-Architecture-v1.0.pdf#page=12), [Micron, especificación de su HBM4](https://investors.micron.com/news/press-release/2025/Micron-Ships-HBM4-to-Key-Customers-to-Power-Next-Gen-AI-Platforms-06-10-2025/default.aspx)

El Kempner Institute midió **aproximadamente 3,07 TB/s** en la prueba de copia FP32 (números de coma flotante de 32 bits) de STREAM-GPU en una H100. Es alrededor del 91 % del pico, con la corrección de errores desactivada según su tabla. La prueba copia un vector en la memoria local de la GPU y mide los bytes que se leen y escriben. Para interpretar esa cifra, conserva tanto el recorrido medido como el patrón de acceso. Una transferencia por PCIe o una pasada de un LLM tiene otro recorrido y otro patrón. [Kempner Institute, metodología y resultados de STREAM-GPU](https://github.com/KempnerInstitute/nvidia-hpc-benchmarks/blob/861a0b5d1c780cd4c245e647f5f01da294c59be4/p4_nvidia_stream/README.md#results)

## 4. Cuándo manda la memoria y cuándo manda el cálculo

En la generación de una sola secuencia, cada paso produce una posición nueva. Las capas densas hacen cálculos con esa posición y vuelven a necesitar los pesos. Si el bloque que toca usar supera la capacidad de la caché, muchos datos se traen de nuevo desde la VRAM. En el *prefill*, varias posiciones de entrada pueden compartir una misma lectura de pesos dentro de una operación matricial. Agrupar peticiones en *decode* también puede aumentar la reutilización. El coste de atender a un contexto largo añade lecturas de la caché KV y puede desplazar el límite.

La **intensidad aritmética** mide cuántas operaciones se hacen por byte movido en un nivel dado de memoria. **FLOP** es una operación de coma flotante. **TFLOP/s** indica billones de esas operaciones por segundo. Si la intensidad es baja para el equipo y los datos llegan más despacio de lo que se pueden procesar, el trabajo está **limitado por memoria** (*memory-bound*). Si las unidades de cálculo se saturan primero, está **limitado por cómputo** (*compute-bound*).

Toma un acelerador hipotético capaz de **120 TFLOP/s** y **600 GB/s** en la precisión y el camino de memoria que estudiamos. El ejemplo supone que los datos reutilizados se cargan una vez y que su tráfico domina sobre el resto.

| Caso didáctico | Trabajo y datos movidos | Tiempo mínimo de cómputo | Tiempo mínimo de memoria |
|---|---|---:|---:|
| Una operación de referencia | 120 mil millones de FLOP y 6 GB | 1 ms | 10 ms |
| Reutilizas los datos en 16 operaciones del mismo tipo | 1,92 billones de FLOP y 6 GB | 16 ms | 10 ms |

El primer caso hace **20 FLOP por byte** y está limitado por el ancho de banda. Incluso con cálculo inmediato, mover esos datos consumiría al menos 10 ms. Al reutilizarlos 16 veces, la intensidad sube a **320 FLOP por byte** y el suelo más alto pasa a ser el del cálculo. El umbral del ejemplo es **120 TFLOP/s ÷ 600 GB/s = 200 FLOP por byte**. Estos tiempos son cotas ideales. El tamaño del lote, las escrituras adicionales y el grado de solapamiento entre cálculo y transferencias afectan al tiempo real. También pueden mandar las latencias si hay muchos accesos pequeños y dependientes.

## 5. El mismo modelo con 24 GiB y con 12 GiB de VRAM

**Con 24 GiB de VRAM disponible**, supón que el motor mantiene los 15,3 GiB de pesos en la GPU junto con su caché y sus áreas de trabajo. Durante el *decode*, el tráfico grande de pesos va de la VRAM a las unidades de cálculo dentro de la GPU. El enlace PCIe participa en la carga y en el intercambio con el sistema. Los pesos residentes se reutilizan de un paso a otro.

**Con 12 GiB de VRAM disponible**, el motor necesita otra estrategia. Un motor que exige mantener todos los pesos en la GPU puede fallar al reservar memoria. Cuando admite un reparto, conviene identificar qué significa aquí *offload*, la asignación de datos o trabajo a otro dispositivo. Dos diseños habituales tienen consecuencias distintas.

1. **Repartir el cálculo por capas.** Algunas capas se guardan en la RAM y se ejecutan en la CPU. Las demás se guardan en la VRAM y se ejecutan en la GPU. En un reparto con un solo punto de paso, cruza una activación. En Qwen3-8B-Base, el vector de una posición tiene 4.096 componentes. Si se transmite en BF16, el vector ocupa **4.096 × 2 bytes = 8 KiB**, suponiendo una sola posición de *decode*. Las capas de CPU también necesitan leer sus pesos desde la RAM y hacer sus operaciones. Su coste puede dominar aunque la activación transferida sea pequeña. [Configuración de Qwen3-8B-Base](https://huggingface.co/Qwen/Qwen3-8B-Base/blob/49e3418fbbbca6ecbdf9608b4d22e5a407081db4/config.json), [llama.cpp, ejemplo de capas asignadas a GPU](https://github.com/ggml-org/llama.cpp/blob/f39148a953e52d6d14e92b73187e9883544dce49/tools/llama-bench/README.md#different-numbers-of-layers-offloaded-to-the-gpu)
2. **Guardar pesos en RAM y calcular en GPU.** Los bloques necesarios se copian al acelerador cuando van a usarse. Es el patrón que documenta, por ejemplo, `cpu_offload` en Hugging Face Accelerate. Supón que 5 GiB de pesos deben cruzar de nuevo en cada paso y el enlace entrega **24 GB/s efectivos**, una cifra didáctica. PCIe 4.0 ×16 ofrece aproximadamente 31,5 GB/s teóricos por sentido antes de la sobrecarga de protocolo. A 24 GB/s, copiar 5 GiB requiere **5 × 2³⁰ bytes ÷ 24.000.000.000 bytes/s ≈ 224 ms**. Si ese tráfico se repite por cada token de una sola secuencia, el enlace impone un techo de **unos 4,5 tokens/s** bajo esos supuestos. [Accelerate, documentación de `cpu_offload`](https://huggingface.co/docs/accelerate/en/package_reference/big_modeling#accelerate.cpu_offload), [PCI-SIG, caudal por generación y número de líneas](https://pcisig.com/sites/default/files/files/PCI-SIG-Seamless_Transition_to_PCIe_5.0_in_System_Implementations_FINAL.pdf#page=6)

Ambos diseños hacen viable un modelo mayor que la VRAM. En el primero interesa medir tiempo de CPU, lecturas de RAM y transferencias de activaciones. En el segundo, el volumen y el tiempo de las copias de pesos explican parte del tiempo por token. Aumentar la RAM amplía cuánto puedes almacenar. El ancho de banda de los canales de RAM, el enlace con la GPU y la ubicación del cálculo determinan cómo puedes aprovecharlo.

La documentación de `llama-bench` muestra una serie medida con el mismo Llama 7B cuantizado en `Q4_0` mayoritariamente, una variante de almacenamiento de los pesos con baja precisión, y con CUDA, el backend que ejecuta el cálculo en las GPU de NVIDIA. En su prueba de generación de 128 tokens, el promedio sube de **40,04 a 54,78 y 71,76 tokens/s** al configurar 30, 32 y 34 capas en la GPU, respectivamente. Ese bloque identifica modelo, formato, motor y comando. La máquina concreta queda sin especificar en la tabla. Sirve para ver el efecto del reparto dentro de la serie. Para trasladar el resultado a otra máquina, registra la CPU, la GPU, los canales de RAM y el tiempo que pasa cada fase en cada dispositivo. [llama.cpp, benchmark con distinto número de capas en GPU](https://github.com/ggml-org/llama.cpp/blob/f39148a953e52d6d14e92b73187e9883544dce49/tools/llama-bench/README.md#different-numbers-of-layers-offloaded-to-the-gpu)

## 6. Qué cambia con memoria físicamente compartida

En un sistema con **memoria unificada física**, como Apple Silicon, la CPU y la GPU pueden acceder a la misma memoria. Un tensor compartido puede usarse desde ambos procesadores sin copiarlo entre dos reservas físicas a través de PCIe. La capacidad sigue siendo un presupuesto común para el sistema operativo, el modelo, su caché y las aplicaciones. El controlador de memoria y la demanda simultánea de CPU y GPU influyen en el ancho de banda efectivo. Metal publica además un valor orientativo de cuánta memoria de trabajo conviene mantener asignada al dispositivo. [Apple, memoria unificada en Metal](https://developer.apple.com/documentation/metal/mtldevice/hasunifiedmemory?language=objc), [Apple, presupuesto de memoria de trabajo](https://developer.apple.com/documentation/metal/mtldevice/recommendedmaxworkingsetsize?changes=__1)

En CUDA, **Unified Memory** también describe un mecanismo de software para que CPU y GPU accedan a memoria gestionada desde un espacio de direcciones común. En configuraciones con memorias físicas separadas se pueden mover páginas de memoria entre dispositivos según dónde se usen. Ahí sigue importando la ruta física y el coste de migrar páginas. Al leer «memoria unificada» en documentación, identifica qué procesadores comparten memoria física y cuáles comparten el modo de acceder a ella. [CUDA 13.5, modelos de memoria unificada y migración de páginas](https://docs.nvidia.com/cuda/archive/13.5.0/cuda-programming-guide/04-special-topics/unified-memory.html)

## Qué debería quedarme de esto

- La capacidad dice si los datos caben. La latencia dice cuánto tarda un acceso. El ancho de banda dice cuánto tráfico sostiene una ruta.
- Al generar, los pesos se reutilizan y la caché KV acumula estado de cada secuencia. Colocar esos datos cerca de donde se calculan las capas reduce transferencias.
- La intensidad aritmética relaciona operaciones con bytes movidos. Reutilizar un bloque de pesos entre varias posiciones puede cambiar el recurso limitante.
- Cuando falta VRAM, sigue el movimiento exacto de datos. Una activación al cruzar de CPU a GPU y varios GiB de pesos por paso tienen costes muy distintos.
- Para diagnosticar un límite, anota dónde residen los pesos, dónde se ejecuta cada capa y cuánto tráfico atraviesa cada tramo.

## Recursos adicionales

- **Guía de buenas prácticas de CUDA 13.5 · intermedio.** Lee las secciones 9.2 y 10.1. Explican cómo se calcula el ancho de banda y por qué las transferencias entre memoria de sistema y de GPU merecen una medición aparte. [Guía de NVIDIA](https://docs.nvidia.com/cuda/archive/13.5.0/cuda-c-best-practices-guide/index.html#bandwidth)
- **Kempner Institute, STREAM-GPU · intermedio.** Empieza por la prueba `COPY` y compárala con `ADD`. Fíjate en qué operaciones se cronometran y qué significa el porcentaje de pico en la tabla. [Metodología y resultados](https://github.com/KempnerInstitute/nvidia-hpc-benchmarks/blob/861a0b5d1c780cd4c245e647f5f01da294c59be4/p4_nvidia_stream/README.md)
- **llama-bench · intermedio.** Busca la serie de capas en GPU. Lee por separado las filas `pp 512` (procesamiento de la entrada) y `tg 128` (generación). Verás cuánto puede cambiar cada fase con un mismo ajuste. [Benchmark de llama.cpp](https://github.com/ggml-org/llama.cpp/blob/f39148a953e52d6d14e92b73187e9883544dce49/tools/llama-bench/README.md#different-numbers-of-layers-offloaded-to-the-gpu)
