# Infraestructura de IA

Curso progresivo sobre cómo se ejecutan los modelos, qué recursos consumen y cómo se pasa de una petición local a un servicio. Empieza por el recorrido de un modelo de lenguaje. Los ejemplos se desarrollan en el texto y las lecturas son opcionales.

**Dos módulos disponibles.** [Empieza por el módulo 1](01-que-ocurre-al-ejecutar-un-llm.md) o [continúa con el módulo 2](02-memoria-y-movimiento-de-datos.md).

## Mapa general

Un modelo de lenguaje grande (**LLM**, *large language model*) convierte una secuencia de tokens en puntuaciones para elegir el siguiente token. Para que eso suceda, el motor de inferencia tiene que cargar el modelo, mover datos y ejecutar operaciones. Si atiende a varias personas, el servidor también tiene que decidir cuándo y con qué recursos ejecuta cada petición.

```mermaid
flowchart TD
    A["Aplicación"] -->|Petición| S["Servicio de inferencia<br/>Cola y agrupación de peticiones"]
    S --> M["Motor de inferencia<br/>Texto → tokens → cálculo → tokens → texto"]
    T["Entrenamiento<br/>Aprende los parámetros a partir de datos"] --> P["Modelo guardado<br/>Arquitectura y pesos"]
    P --> M
    M -->|Envía operaciones y mueve datos| H["Equipo<br/>Procesadores, memoria y enlaces"]
    M -->|Entrega texto a medida que se genera| S
    S -->|Respuesta| A
```

En **una máquina**, la unidad central de procesamiento (**CPU**) ejecuta código de propósito general. La unidad de procesamiento gráfico (**GPU**) puede hacer muchas operaciones numéricas en paralelo. Para dimensionar una ejecución, cuenta cuánto hay que guardar, cuántas operaciones se necesitan y cuántos bytes tienen que cruzar cada enlace. Un equipo puede tener capacidad de memoria para cargar el modelo y estar limitado por la velocidad a la que entrega datos a las unidades de cálculo.

En **un servicio**, agrupar peticiones permite compartir parte del trabajo, como reutilizar pesos al procesar varias secuencias en una misma operación. También aparecen la espera en cola y la memoria que necesita cada petición activa. Con varios aceleradores, estén en una máquina o conectados por red, puedes **replicar** el modelo para repartir usuarios o **dividirlo** para repartir memoria y cálculo. Al dividirlo, los resultados intermedios pueden tener que cruzar enlaces antes de que termine el cálculo.

En **la aplicación**, un asistente documental puede añadir pasajes relevantes a la entrada. Eso es generación aumentada por recuperación (**RAG**, *retrieval-augmented generation*). Un agente puede encadenar varias inferencias con llamadas a herramientas. Su tiempo de respuesta depende de todo el recorrido, incluidas las esperas fuera del modelo.

## Índice razonado

### I. La petición y los recursos que consume

Aprenderás a seguir una petición y a estimar qué exige en memoria y cálculo. Es la base para interpretar una máquina real.

1. **[Qué ocurre al ejecutar un LLM](01-que-ocurre-al-ejecutar-un-llm.md).** Del texto al primer token y los siguientes.
2. **[Memoria y movimiento de datos](02-memoria-y-movimiento-de-datos.md).** Capacidad, ancho de banda, latencia y residencia.
3. **Qué hace una GPU.** Paralelismo y relación entre operaciones y bytes movidos.
4. **Representación numérica y cuantización.** Cuánto ocupan los pesos y qué implica comprimirlos.
5. **Atención, contexto y caché.** Qué se guarda por petición y cómo crece.

### II. Del equipo físico al software de ejecución

Una vez sabes qué trabajo hay que hacer, puedes situarlo en el equipo y entender qué impone cada enlace o capa de software.

6. **NVIDIA, AMD y Apple Silicon.** Arquitecturas y compatibilidad de sus ecosistemas.
7. **Arquitectura de la máquina.** Procesador, memoria, almacenamiento y topología.
8. **Interconexión.** Qué ocurre cuando los datos salen del acelerador.
9. **Multi-GPU y cómputo distribuido.** Qué se reparte, qué se replica y qué se comunica.
10. **Motores y entornos de ejecución.** Qué papel juega cada pieza de software.

### III. De una petición a un sistema de IA

Con el motor situado, puedes distinguir el trabajo del modelo de las esperas y decisiones de la aplicación que lo invoca.

11. **Inferencia en profundidad.** Cómo se eligen y entregan los tokens y qué trabajo se puede ahorrar.
12. **Servicio de inferencia bajo concurrencia.** Colas, lotes y capacidad para varios usuarios.
13. **RAG.** De la indexación documental al contexto que recibe el modelo.
14. **Agentes.** Herramientas, estado, orquestación y coste de una tarea completa.

### IV. Cargas que cambian las reglas

El recorrido de inferencia de texto sirve de referencia para reconocer qué operaciones, datos y dependencias añade cada carga.

15. **Entrenamiento y adaptación.** Gradientes, memoria adicional y formas de ajustar un modelo.
16. **Modelos de mezcla de expertos.** Parámetros totales, trabajo por token y comunicación.
17. **Modelos multimodales.** Qué cambia con visión, voz, imagen y vídeo.

### V. Medir, dimensionar y operar

Las herramientas de los bloques anteriores permiten pasar de una cifra de catálogo a una hipótesis comprobable y de una máquina a un servicio operable.

18. **Benchmarks y diagnóstico.** Cómo leer pruebas de rendimiento y comprobar una hipótesis.
19. **Fichas técnicas de hardware.** Qué predice cada cifra para una carga determinada.
20. **Estaciones de trabajo y servidores.** Qué resuelve cada tipo de equipo.
21. **Centro de datos y escala.** Redes, almacenamiento, planificación y tolerancia a fallos.
22. **Nube y costes.** Aprovisionamiento, utilización y coste por token o tarea.
23. **Eficiencia como diagnóstico.** Elegir una optimización a partir del límite medido.
24. **Estado actual de la infraestructura de IA.** Panorama fechado y comparación de dos arquitecturas para un asistente documental.
