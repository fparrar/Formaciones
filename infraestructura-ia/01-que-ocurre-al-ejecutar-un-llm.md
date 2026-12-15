# Módulo 1 · Qué ocurre al ejecutar un LLM

[Índice del curso](curso-infraestructura-ia.md) · [Módulo 2 · Memoria y movimiento de datos](02-memoria-y-movimiento-de-datos.md)

Imagina que en tu ordenador tienes cargado **Qwen3-8B-Base** y le das el texto «La capital de Francia es». Lo tratamos como una petición de completar texto. Vamos a seguir una continuación posible, « París», desde los identificadores que entran al modelo hasta las dos piezas que salen. Qwen documenta que el modelo tiene **8,2 mil millones de parámetros y 36 capas**. [Ficha oficial de Qwen3-8B-Base](https://huggingface.co/Qwen/Qwen3-8B-Base)

## 1. El texto se convierte en identificadores

El **tokenizador** trocea el texto y asigna a cada pieza un identificador de su vocabulario. La tabla procede de ejecutar el tokenizador publicado por Qwen sobre el texto literal, con la biblioteca Tokenizers 0.22.1 y sin añadir tokens especiales. [Archivos de Qwen3-8B-Base en la revisión 49e3418](https://huggingface.co/Qwen/Qwen3-8B-Base/tree/49e3418fbbbca6ecbdf9608b4d22e5a407081db4)

| Fragmento | `"La"` | `" capital"` | `" de"` | `" Franc"` | `"ia"` | `" es"` |
|---|---:|---:|---:|---:|---:|---:|
| Identificador | 8747 | 6722 | 409 | 9694 | 685 | 1531 |

«Francia» ocupa dos tokens. El espacio también puede formar parte de un fragmento. Al tokenizar `"París"`, el primero es `"Par"`, identificador 4272. Con un espacio delante, `" París"` empieza por `" Par"`, identificador 4270. Ambos terminan en `"ís"`, identificador 23422. Por eso se mide la entrada después de tokenizarla. En un chat, la entrada también puede incluir las instrucciones de sistema, el historial y los marcadores de rol que añade la aplicación.

## 2. Qué significa cargar un 8B

Un modelo entrenado reúne una arquitectura y un conjunto de parámetros aprendidos. La **arquitectura** define qué operaciones realiza la red y cómo se encadenan. Los **parámetros** son los números ajustados al entrenar esa red. Los coeficientes que multiplican componentes en una operación son **pesos**. En infraestructura solemos llamar «pesos» al conjunto de parámetros guardados. La **B** viene de *billion*, mil millones. Un 70B tiene en torno a setenta mil millones de parámetros.

Un ejemplo pequeño muestra el papel de los pesos. Si el vector de entrada tiene dos componentes, `[2, 1]`, cada fila de una matriz de pesos de 3 × 2 produce una componente de salida. Con las filas `[1, 0]`, `[0, 1]` y `[2, 3]`, sale `[2, 1, 7]`. El siete viene de `2 × 2 + 3 × 1`. La GPU realiza operaciones de este tipo sobre matrices mucho mayores y aprovecha el paralelismo entre filas y, cuando puede, entre tokens.

El número de parámetros permite una primera estimación. Si guardas 8,2 mil millones en **BF16** (*bfloat16*, un formato de coma flotante de 16 bits), cada valor ocupa 2 bytes.

**8,2 × 10⁹ parámetros × 2 bytes por parámetro ≈ 16,4 GB ≈ 15,3 GiB de pesos.**

Un GB son mil millones de bytes. Un GiB son 2³⁰ bytes. En este caso el índice de los archivos de pesos declara **16.383.567.872 bytes de tensores**. La memoria que necesita la ejecución incluye además el estado de cada secuencia y el espacio de trabajo del motor. [Ficha de Qwen3-8B-Base](https://huggingface.co/Qwen/Qwen3-8B-Base), [índice de pesos de la revisión utilizada](https://huggingface.co/Qwen/Qwen3-8B-Base/blob/49e3418fbbbca6ecbdf9608b4d22e5a407081db4/model.safetensors.index.json)

## 3. Qué les hace el Transformer a esos seis tokens

El identificador 9694 sirve para buscar una fila de la tabla de **embeddings**. Cada fila es un vector aprendido que el modelo usa como representación inicial del token. Los seis identificadores se convierten así en seis vectores. La red incorpora la posición de los tokens y transforma sus representaciones capa tras capa.

Un **Transformer** es una arquitectura que utiliza la atención para combinar información entre posiciones. En cada bloque nos interesan dos operaciones. [Vaswani y otros, *Attention Is All You Need*, §§ 3.1–3.3](https://papers.neurips.cc/paper_files/paper/2017/file/3f5ee243547dee91fbd053c1c4a845aa-Paper.pdf)

- **Atención.** La posición de `" es"` puede incorporar información de las piezas anteriores, incluidas las de «capital» y «Francia». En la atención **causal**, cada posición puede usar su propio token y los anteriores. La operación calcula cuánto contribuye cada posición y combina sus vectores. Esas contribuciones dependen del texto que está procesando el modelo.
- **Red *feed-forward*.** Transforma cada vector por separado. Utiliza la misma red para mezclar las componentes del vector en cada posición. La atención hace circular información entre posiciones. Esta red transforma lo que cada posición ya ha reunido.

En el modelo **denso** del ejemplo, los tokens atraviesan las mismas redes principales de cada capa. En un modelo de **mezcla de expertos** (**MoE**, *mixture of experts*), algunas capas tienen varias redes y un enrutador elige cuáles ejecutar para cada token. La ficha de Qwen3-30B-A3B-Base declara 30,5 mil millones de parámetros totales y 3,3 mil millones activos. Los activos dan una primera idea del trabajo de cálculo por token. Los totales sirven para estimar la memoria de pesos, porque otros tokens pueden activar otros expertos. [Ficha oficial de Qwen3-30B-A3B-Base](https://huggingface.co/Qwen/Qwen3-30B-A3B-Base)

## 4. Del primer token al segundo

**Prefill** es el procesamiento inicial de la entrada. El motor conoce los seis tokens del ejemplo y puede agrupar gran parte del trabajo de sus posiciones en operaciones paralelas dentro de cada capa. Al terminar el recorrido, el modelo convierte el vector de la última posición en **logits**, una puntuación por cada token candidato del vocabulario. El motor puede elegir el de mayor puntuación o aplicar una regla de muestreo. Para seguir el ejemplo, supongamos que elige 4270, `" Par"`. [NVIDIA, fases de la inferencia autorregresiva](https://developer.nvidia.com/blog/?p=73739)

Durante el prefill también se guardan dos conjuntos de vectores por capa para los tokens de entrada. Son las **claves** y **valores**, de donde viene **caché KV** (*key-value cache*). Las claves ayudan a calcular cuánto peso dar a una posición cuando se atiende a ella. Los valores contienen la información que se combinará. Al guardarlos, el siguiente paso puede consultarlos directamente. [Hugging Face, funcionamiento de la caché](https://huggingface.co/docs/transformers/main/en/cache_explanation)

**Decode** es el bucle que continúa la generación. El motor introduce el token recién elegido, `" Par"`, procesa esa nueva posición usando la caché de los seis tokens anteriores y añade sus propias claves y valores. De ahí salen nuevas puntuaciones. Si elige 23422, `"ís"`, los dos fragmentos reconstruyen `" París"`. Para calcular lo que viene después debe procesar `"ís"`. Esa dependencia explica el nombre **autorregresiva**. Cada elección pasa a formar parte de la entrada que condiciona la siguiente.

En esta ejecución básica, distintas peticiones pueden avanzar en paralelo. Dentro de una petición, calcular una posición futura depende de conocer el token que ocupará la posición anterior. El motor repite el ciclo hasta elegir un token de fin o alcanzar el límite de generación, entre otras condiciones de parada.

## 5. Qué hace el equipo con todo ese trabajo

En un equipo con GPU dedicada, el motor suele mantener los pesos en la memoria del acelerador (**VRAM**, *video random-access memory*) cuando caben. La tokenización y la coordinación suelen ejecutarse en la CPU. La GPU mueve bloques de pesos desde su memoria hacia las unidades de cálculo, multiplica matrices, combina resultados y lee o actualiza la caché KV. Con el modelo cargado, gran parte del tráfico relevante ocurre dentro de la propia GPU.

En el prefill, muchos tokens pueden aprovechar los mismos pesos en una operación. En el decode de una sola secuencia, cada vuelta añade una posición y vuelve a acceder a muchos pesos. Si los datos tardan más en llegar de lo que las unidades de cálculo tardan en procesarlos, el límite es el **ancho de banda de memoria**, los bytes que se pueden mover por segundo. El contexto, la agrupación de peticiones y la representación de los pesos pueden cambiar dónde está el límite. [NVIDIA, cómputo y movimiento de datos durante inferencia](https://developer.nvidia.com/blog/?p=73739)

En **inferencia** se usan los parámetros aprendidos para producir una salida y se modifica estado temporal como la caché. En **entrenamiento**, una pasada hacia delante calcula predicciones que se pueden comparar con los siguientes tokens de un texto conocido. A partir del error se hace una pasada hacia atrás para calcular los **gradientes**, que indican cómo variaría el error al cambiar los parámetros. Un optimizador usa los gradientes para ajustar los parámetros que se entrenan. Durante ese proceso también se necesitan resultados intermedios de las capas y, según el optimizador, datos sobre actualizaciones previas. Parte del coste extra viene de ese cálculo hacia atrás y de la memoria necesaria para hacerlo.

## 6. Cómo se ve desde fuera

La **latencia** es el tiempo entre dos eventos de una petición. Cuando la respuesta se entrega mientras se genera (*streaming*), interesa medir cuánto tarda en aparecer el primer texto y a qué ritmo llega el resto.

- **TTFT** (*time to first token*) es el tiempo hasta el primer token. Medido desde el cliente, puede incluir red, espera en cola, tokenización y prefill. También influyen las etapas que el servicio ejecute antes de entregar texto.
- **TPOT** (*time per output token*) es el tiempo medio por token de salida posterior al primero, según la convención que usaremos. Se divide el tiempo entre el primer y el último token por el número de intervalos entre ellos. Para cinco tokens hay cuatro intervalos. Al leer un benchmark, comprueba los eventos que usa el cronómetro y si un fragmento de respuesta puede agrupar varios tokens. [vLLM 0.34.0, definiciones de latencia](https://docs.vllm.ai/en/v0.34.0/benchmarking/cli/#understanding-the-latency-metrics)

La siguiente cronología usa **tiempos didácticos**. Son dos peticiones al mismo sistema que producen cinco tokens de salida. Alargamos la entrada y mantenemos fijo el ritmo posterior para aislar el tiempo de arranque. Suponemos que llega un token en cada evento.

| Evento | Entrada corta | Entrada larga |
|---|---:|---:|
| Envío de la petición | 0 ms | 0 ms |
| Llega el primer token | 200 ms | 900 ms |
| Llega el segundo token | 240 ms | 940 ms |
| Llega el tercer token | 280 ms | 980 ms |
| Llega el cuarto token | 320 ms | 1.020 ms |
| Llega el quinto token | 360 ms | 1.060 ms |

Con la entrada corta, el **TTFT es 200 ms** y el **TPOT es (360 − 200) / 4 = 40 ms por token**. Con la larga, el TTFT sube a **900 ms** y el TPOT sigue en **(1.060 − 900) / 4 = 40 ms por token**. En las dos, el ritmo posterior al primero es **1.000 / 40 = 25 tokens/s**. La persona que envía la entrada larga espera 700 ms más para ver texto. En una ejecución real, un contexto mayor también puede cambiar el ritmo posterior.

El **rendimiento agregado** (*throughput*) cuenta cuánto produce todo el sistema en un intervalo. En otro ejemplo ilustrativo, si una persona recibe 25 tokens/s, el sistema entrega 25 tokens/s en total. Si cuatro personas generan a la vez y cada una recibe 20 tokens/s durante el mismo intervalo, el sistema entrega **4 × 20 = 80 tokens/s**. El servicio produce más en conjunto y cada respuesta avanza más despacio. Para interpretar «80 tokens/s», necesitas saber si la cifra cuenta tokens de entrada o de salida, si mide a una persona o al servidor y bajo qué carga se obtuvo.

## Qué debería quedarme de esto

- «8B» cuenta parámetros. Para estimar memoria necesitas saber cuánto ocupa cada valor y sumar el espacio que requiere la ejecución.
- El prefill procesa las posiciones de entrada, inicializa la caché KV y proporciona las puntuaciones para elegir el primer token.
- Cada paso de decode incorpora el token anterior y reutiliza trabajo guardado para calcular el siguiente.
- Ejecutar un modelo exige operaciones y movimiento de datos. La capacidad de memoria, el ancho de banda y la capacidad de cálculo responden a preguntas distintas.
- El TTFT mide la espera inicial. El TPOT describe el ritmo posterior por petición. El rendimiento agregado describe cuánto trabajo completa el servicio.

## Recursos adicionales

- **Qwen3-8B-Base · introductorio.** Lee *Model Overview*. Los datos de parámetros y capas conectan una ficha real con la estimación de memoria del ejemplo. [Ficha oficial del modelo](https://huggingface.co/Qwen/Qwen3-8B-Base)
- **Hugging Face Transformers · intermedio.** Empieza por el esquema de atención y fíjate en qué claves y valores se reutilizan cuando hay un token nuevo. [How caching works](https://huggingface.co/docs/transformers/main/en/cache_explanation)
- **vLLM 0.34.0 · intermedio.** Lee el ejemplo donde un evento de la respuesta contiene varios tokens. Aclara por qué el tiempo entre eventos y el tiempo por token pueden dar cifras distintas. [Understanding the Latency Metrics](https://docs.vllm.ai/en/v0.34.0/benchmarking/cli/#understanding-the-latency-metrics)
