# OpenCode desde cero

**Nivel inicial · Unas 2 horas · OpenCode 2.4.1 (V2) · Linux**

Empieza en la pantalla «Ask anything…» y termina con un cambio probado en un juego de rol pequeño. Aprenderás a elegir cuándo pedir una explicación, cuándo pedir un plan y cuándo dejar que el agente edite archivos. La primera lección se puede hacer con OpenCode ya abierto. Para el laboratorio hacen falta Git y Python 3.

| Lección | Tiempo orientativo | Qué vas a practicar |
|---|---:|---|
| [1. Tu primera conversación](#1-tu-primera-conversación) | 10 min | Escribir una petición y reconocer el agente y el modelo |
| [2. Abrir y entender un proyecto](#2-abrir-y-entender-un-proyecto) | 20 min | Crear el laboratorio y seguir el recorrido de una partida |
| [3. Planificar, editar y verificar](#3-planificar-editar-y-verificar) | 25 min | Añadir una regla, leer el diff y ejecutar pruebas |
| [4. Sesiones, instrucciones y permisos](#4-sesiones-instrucciones-y-permisos) | 20 min | Recuperar una conversación y entender qué se conserva |
| [5. Qué coordina al agente](#5-qué-coordina-al-agente) | 20 min | Entender el arnés y crear un comando reutilizable |
| [6. Reto final](#6-reto-final) | 25 min | Diseñar y comprobar una segunda regla por tu cuenta |

## 1. Tu primera conversación

La **TUI** es la interfaz dibujada dentro de la terminal. En el campo central puedes escribir en español. Pulsa **Enter** para enviar y **Mayús+Enter** para insertar una línea. Prueba esta petición con el modelo que ya aparece debajo del campo, por ejemplo Big Pickle.

> Explícame en dos frases la diferencia entre el agente seleccionado y el modelo que selecciono en OpenCode. Responde usando solo esta pregunta y sin consultar archivos.

El **modelo** genera las respuestas y propone acciones. El **agente** es la configuración con la que OpenCode le encarga la tarea y le da acceso a herramientas. Cambiar de Build a Plan cambia la forma de trabajar con el proyecto. El selector de modelos cambia el modelo usado en la sesión. El **proveedor** es el servicio que ofrece acceso al modelo.

| En el cuadro de OpenCode | Para qué sirve |
|---|---|
| Una frase normal | Enviar una petición al agente |
| `Ctrl+P` o escribir `/` | Buscar acciones y comandos de OpenCode |
| `Mayús+Tab` o `/agents` | Cambiar de agente. Comprueba el nombre debajo del cuadro |
| `/models` | Ver los modelos disponibles para la sesión |
| `/new` y `/sessions` | Abrir una conversación nueva y recuperar una anterior |
| `@` seguido del nombre de un archivo | Buscar y añadir ese archivo a la petición |
| `!git status` | Ejecutar Git desde el cuadro. `!` al comienzo activa el modo de terminal |

**Comprueba tu avance.** Abre y cierra el menú con `Ctrl+P` y `Esc`. Cambia a **Plan** y localiza qué texto de la interfaz indica el agente. [Guía oficial de la TUI](https://opencode.ai/docs/cli/tui) · [Selección de modelos](https://opencode.ai/docs/models/)

Si aparece un error de acceso al enviar la petición, abre `/models` y comprueba qué modelos ofrece tu instalación. Puedes seguir practicando los atajos y la navegación mientras resuelves el acceso al proveedor.

## 2. Abrir y entender un proyecto

OpenCode usa el directorio desde el que lo arrancas para buscar archivos y ejecutar comandos. Si aparece `~` debajo del cuadro, estás en tu carpeta personal. Para explorar código, abre una sesión en la carpeta del proyecto que quieres entender. El laboratorio crea un repositorio local en una carpeta temporal con una partida ficticia. [Proyectos y directorios en OpenCode](https://opencode.ai/docs/cli/tui#projects-and-directories)

### Preparar el laboratorio

Pega este bloque en una **terminal normal**. La última línea abre OpenCode. El bloque imprime la ruta del laboratorio para que puedas reutilizarla desde otra terminal.

```bash
(
set -e
laboratorio_opencode=$(mktemp -d /tmp/curso-opencode.XXXXXX)
cd "$laboratorio_opencode"
git init -q

cat > estado.json <<'EOF'
{"personaje": "Irene", "salud": 3, "max_salud": 5}
EOF

cat > partida.py <<'EOF'
import json
from pathlib import Path


def cargar_estado(ruta):
    return json.loads(Path(ruta).read_text(encoding="utf-8"))
EOF

cat > test_partida.py <<'EOF'
import unittest
from pathlib import Path

from partida import cargar_estado


class TestPartida(unittest.TestCase):
    def test_carga_el_estado_guardado(self):
        ruta = Path(__file__).with_name("estado.json")
        self.assertEqual(
            cargar_estado(ruta),
            {"personaje": "Irene", "salud": 3, "max_salud": 5},
        )
EOF

printf '__pycache__/\n' > .gitignore
python3 -B -m unittest -v
git add .gitignore estado.json partida.py test_partida.py
git -c user.name='Curso OpenCode' -c user.email='curso-opencode@example.invalid' \
    commit -qm 'Estado inicial del laboratorio'
pwd
opencode
)
```

### Leer antes de editar

En OpenCode, selecciona **Plan**. Al escribir `@partida.py` y `@estado.json`, elige cada archivo en el menú que aparece. Haz esta petición.

> Usa @partida.py y @estado.json. Explícame dónde vive la salud del personaje antes de cargar la partida y dónde vive después. Señala la función que hace la lectura y dime qué prueba existe. Limítate a inspeccionar.

**Respuesta esperada.** `estado.json` guarda la partida en disco. `cargar_estado` lee ese archivo y devuelve un diccionario de Python en memoria. `test_partida.py` comprueba los datos que devuelve. Si quisieras aplicar una regla de curación, podrías calcularla sobre el diccionario con independencia de cómo se cargó. Eso permite probar la regla en memoria. En un juego mayor, la misma decisión ayuda a mantener la lógica de juego independiente de la forma de guardar la partida.

**Comprueba tu avance.** Ejecuta `!git status --short` dentro de OpenCode. Una salida vacía indica que los archivos del laboratorio siguen como en el commit inicial.

## 3. Planificar, editar y verificar

**Plan** sirve para explorar y proponer cambios. En V2, su configuración de serie impide las ediciones normales del proyecto y admite archivos de plan propios de OpenCode. **Build** puede editar y ejecutar herramientas según los permisos aplicables. Usa Plan cuando te interese discutir dónde va un cambio. Para una tarea corta cuyo alcance ya tienes claro, puedes ir directamente a Build y revisar el resultado. [Agentes incluidos en OpenCode](https://opencode.ai/docs/agents/)

### Añadir una regla de curación

1. En **Plan**, envía esta petición.

   > Propón cómo añadir `aplicar_curacion(estado, puntos)` para que el personaje recupere salud sin superar `max_salud`. Los puntos serán enteros. Cero deja la salud igual y un valor negativo produce `ValueError`. La función debe devolver un diccionario nuevo, conservar los demás campos y trabajar en memoria. Dime qué archivos tocarías y cómo probarías cada caso. Limítate a elaborar el plan.

2. Lee el plan. El cambio puede resolverse en `partida.py` y `test_partida.py`. Luego cambia a **Build** en la misma conversación.

   > Implementa el plan en `partida.py` y `test_partida.py`. Conserva el comportamiento de `cargar_estado`. Cubre curación normal, tope, cero, puntos negativos y que el diccionario original quede intacto. Ejecuta `python3 -B -m unittest -v` y dime qué resultado dio. Déjame los cambios para revisarlos con Git.

3. Comprueba el resultado en el propio OpenCode. Envía cada línea por separado. `git diff` muestra las líneas cambiadas respecto al estado de partida mientras sigan sin preparar para commit. `git status --short` también revela archivos nuevos que el diff normal no muestra.

   ```text
   !git status --short
   !git diff -- partida.py test_partida.py
   !python3 -B -m unittest -v
   ```

**Criterio de aceptación.** Con salud `3` y máximo `5`, sumar `1` da `4`, sumar `4` da `5` y sumar `0` da `3`. Los puntos negativos provocan `ValueError`. El estado de partida sigue intacto, tanto el diccionario original como `estado.json`. La prueba de carga sigue pasando. Si el agente afirma que pasó una comprobación, busca su salida en la sesión o ejecútala tú.

## 4. Sesiones, instrucciones y permisos

### Volver al punto en que estabas

Usa `/new` y comprueba que empiezas una conversación nueva. Esto abre otro historial. Los cambios del directorio siguen en el disco y se ven con `!git status --short`. Vuelve con `/sessions` a la conversación donde planificaste la curación y comprueba que el plan sigue en el historial. [Sesiones en la TUI](https://opencode.ai/docs/cli/tui#sessions)

### Convertir una decisión en una instrucción del proyecto

Abre la carpeta del laboratorio en tu editor con la ruta que imprimió `pwd`. Crea `AGENTS.md` junto a `partida.py`. El **contexto** es la información que se entrega al modelo para responder. El historial sirve para recuperar decisiones de una conversación. `AGENTS.md` aporta al contexto indicaciones que conviene tener también en sesiones futuras. Escribe esto en el archivo.

```markdown
# Instrucciones del laboratorio

- Conserva `estado.json` como ejemplo de partida para las pruebas.
- Pon las reglas de juego en `partida.py` como funciones que reciben el estado.
- Ejecuta `python3 -B -m unittest -v` después de cambiar una regla.
```

Abre otra sesión y pregunta qué comando de pruebas indica el proyecto. Así puedes comprobar que una decisión dejó de depender del historial anterior. [Instrucciones de proyecto en OpenCode](https://opencode.ai/docs/instructions/)

### Observar una petición de permiso

En el laboratorio, crea `opencode.json` con este contenido. Una instrucción orienta al modelo. Una regla de permisos decide qué hace OpenCode cuando el agente invoca una herramienta.

```json
{
  "$schema": "https://opencode.ai/config.json",
  "permissions": [
    { "action": "shell", "resource": "*", "effect": "ask" },
    { "action": "shell", "resource": "git status *", "effect": "allow" }
  ]
}
```

En **Build**, pide «Ejecuta `git status --short` y luego `python3 -B -m unittest -v`, como dos llamadas de terminal». Con estas reglas y las aprobaciones por defecto, el primer comando pasa, el segundo pide permiso y puedes concederlo una vez. Haz la petición como frase normal para ver la llamada del agente. Las reglas se leen en orden y gana la última que encaja. `ask` pide autorización, `allow` continúa y `deny` bloquea. Si tu instalación tiene otras reglas o aprobaciones para este proyecto, el resultado puede variar. [Reglas y aprobaciones en OpenCode V2](https://opencode.ai/docs/permissions/)

## 5. Qué coordina al agente

El **arnés del agente** (*agent harness*) es el software que organiza cómo trabaja el modelo con su entorno. En este curso, OpenCode cumple esa función. Reúne las instrucciones, envía el contexto al modelo, interpreta sus propuestas de usar herramientas, aplica los permisos y devuelve el resultado de cada acción. La **orquestación** es esa coordinación de pasos. Una tarea como «añade curación» puede requerir varias llamadas al modelo y varias operaciones sobre el repositorio.

```mermaid
flowchart LR
    U[Petición del usuario] --> O[OpenCode]
    I[Historial y AGENTS.md] --> O
    O -->|Contexto| M[Modelo]
    M -->|Respuesta o propuesta de herramienta| O
    O -->|Permiso y ejecución| T[Lectura, edición o terminal]
    T -->|Resultado| O
    O -->|Respuesta y actividad| U
```

| Concepto | Dónde lo viste en el laboratorio | Aplicación a un juego |
|---|---|---|
| Herramienta | Leer un archivo, editar código o lanzar las pruebas | El narrador podría consultar la ficha de un personaje mediante una función con parámetros definidos |
| Contexto | La petición, `AGENTS.md` y los datos que se incorporan al turno | Enviar al narrador la escena actual y los personajes presentes |
| Memoria | Recuperar el historial de una sesión y poder volver a consultar decisiones registradas | Guardar un resumen de lo ocurrido en sesiones anteriores para recuperarlo cuando haga falta |
| Estado | Los datos que cambian durante el trabajo, como el contenido actual de los archivos | La salud, el inventario o la escena activa pertenecen al estado de la partida. El motor puede validarlos y guardarlos |
| Evaluación | Las pruebas de la regla de curación comparan resultados con lo esperado | Una prueba del motor comprueba que se respeta el máximo. Una evaluación del narrador podría comprobar que aplica correctamente una regla en una escena de ejemplo |
| Observabilidad | Ver qué herramienta se llamó y leer el diff y la salida de pruebas | Registrar qué acción pidió el narrador, qué regla aplicó el motor y qué resultado devolvió |

En una aplicación de rol puedes dejar al modelo proponer una acción y hacer que el motor valide y aplique la regla. Por ejemplo, el narrador propone «el personaje toma una poción», el motor calcula la salud y el narrador describe el resultado que recibe. Eso permite probar el cálculo por separado y reconstruir lo ocurrido cuando algo falla.

### Reutilizar una petición de revisión

Crea `.opencode/commands/revisar-regla.md` dentro del laboratorio, incluidas las carpetas `.opencode` y `commands`. Su texto convierte una petición que repites en un comando con argumento.

```markdown
---
description: Revisar una regla de juego y sus pruebas
agent: plan
---

Revisa $ARGUMENTS y contrástalo con test_partida.py. Describe la regla, señala
un caso límite que falte por comprobar si lo hay y cita el lugar del código.
Limítate a revisar.
```

Ejecuta `/revisar-regla partida.py` en la TUI. OpenCode sustituye `$ARGUMENTS` por `partida.py` y usa el agente indicado. Para una revisión puntual, escribe la petición directamente. Si quieres repetir el mismo formato tras cada regla, el comando te ahorra redactarlo. Si necesitas conectar una capacidad externa, **MCP** (*Model Context Protocol*) es un protocolo que permite a OpenCode descubrir y usar, por ejemplo, herramientas de un servidor de documentación. Cada conexión añade herramientas que revisar y mantener. El laboratorio funciona con las herramientas integradas. [Comandos personalizados](https://opencode.ai/docs/commands/) · [Servidores MCP](https://opencode.ai/docs/mcp-servers/) · [Herramientas de OpenCode](https://opencode.ai/docs/tools/)

## 6. Reto final

Añade `aplicar_danio(estado, puntos)` en `partida.py` usando el mismo patrón. La función recibe puntos enteros, devuelve un diccionario nuevo y aplica el daño con un mínimo de `0` de salud. Cero deja la salud igual. Los negativos producen `ValueError`. Conserva los demás campos y la partida guardada.

1. Abre otra sesión en el laboratorio, usa **Plan** y escribe tú la petición. Incluye resultado esperado, archivos afectados y forma de comprobarlo.
2. Pasa a **Build** y añade la regla y sus pruebas. Revisa las llamadas que hace y responde a las solicitudes de permiso conforme a lo que estás practicando.
3. Revisa con `/revisar-regla partida.py`, si creaste el comando. Ejecuta tú `!python3 -B -m unittest -v` y mira el diff con `!git diff -- partida.py test_partida.py`.

| Caso de prueba | Resultado esperado con salud inicial `3` |
|---|---|
| Daño `1` | Salud `2` |
| Daño `9` | Salud `0` |
| Daño `0` | Salud `3` |
| Daño `-1` | `ValueError` |
| Independencia del estado | El diccionario original y el archivo `estado.json` mantienen sus valores. El resultado conserva `personaje` y `max_salud` |

Da el reto por terminado cuando coincidan el diff, los resultados y lo que puedes explicar sobre el cambio. Identifica una decisión que dejarías en `AGENTS.md`, una regla que probarías en código y un evento que querrías registrar para entender qué hizo un narrador automático durante una partida.
