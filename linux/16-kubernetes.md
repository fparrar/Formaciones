# 16. Kubernetes: despliegue, servicio y reversión

[← Anterior](15-aws-azure.md) · [Índice](README.md) · [Siguiente →](17-ansible.md) · 5 h

**Meta.** Comprobar la sustitución automática de un pod y revertir una actualización que no llega a estar preparada.

## Estado deseado

La API almacena objetos que describen el resultado deseado. Los controladores comparan esa declaración con el estado observado. El planificador asigna pods a nodos y el kubelet de cada nodo coordina su ejecución. Un pod agrupa contenedores con red compartida y un ciclo de vida común. Su dirección puede cambiar al sustituirlo.

Un Deployment gestiona revisiones y ReplicaSets. El ReplicaSet mantiene el número de pods. Un Service selecciona pods por etiquetas y ofrece un destino estable dentro del clúster. La sonda de preparación decide si una réplica debe recibir tráfico. La de vida puede provocar el reinicio del contenedor. Utilizar como sonda de vida una dependencia externa caída puede multiplicar el fallo.

## Preparar las herramientas

En Ubuntu x86-64, si faltan las herramientas, usa un directorio temporal y sigue este bloque por etapas. Comprueba las sumas antes de instalar. Para otra arquitectura consulta las páginas de [kind](https://kind.sigs.k8s.io/docs/user/quick-start/) y [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/).

~~~bash
(
  set -eu
  test "$(uname -m)" = x86_64
  cd "$(mktemp -d)"
  ver=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
  url="https://dl.k8s.io/release/$ver/bin/linux/amd64/kubectl"
  curl -fsSLo kubectl "$url"
  curl -fsSLo kubectl.sha256 "$url.sha256"
  echo "$(cat kubectl.sha256)  kubectl" | sha256sum -c -
  origen=https://github.com/kubernetes-sigs/kind/releases/download/v0.33.0
  curl -fsSLO "$origen/kind-linux-amd64"
  curl -fsSLO "$origen/kind-linux-amd64.sha256sum"
  sha256sum -c kind-linux-amd64.sha256sum
  sudo install -m 755 kubectl /usr/local/bin/kubectl
  sudo install -m 755 kind-linux-amd64 /usr/local/bin/kind
)
~~~

Si falla la verificación, detente. Comprueba que kubectl se mantiene a una versión menor como máximo del servidor. En un clúster ya existente utiliza la versión compatible con ese servidor.

## Laboratorio · Dos réplicas locales

Utiliza Docker en una VM de prácticas con al menos 4 GiB disponibles y las herramientas kind y kubectl instaladas para tu arquitectura. Comprueba `kind version`, `kubectl version --client` y `kind get clusters`. El nombre aula debe estar libre. Crea un clúster de un nodo con `kind create cluster --name aula --wait 120s`. Trabaja siempre con ese contexto explícito.

~~~bash
k() { kubectl --context kind-aula "$@"; }
k get nodes
k create namespace curso
k -n curso create deployment portada --image=nginx:stable-alpine --replicas=2
k -n curso patch deployment portada --type=strategic -p \
  '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","readinessProbe":{"httpGet":{"path":"/","port":80},"periodSeconds":3}}]}}}}'
k -n curso rollout status deployment/portada --timeout=180s
k -n curso expose deployment portada --port=80 --target-port=80
k -n curso get pods -o wide --show-labels
k -n curso get endpointslices
~~~

Espera dos pods Ready. En otra consola ejecuta `kubectl --context kind-aula -n curso port-forward service/portada 18086:80`. Prueba `curl -I http://127.0.0.1:18086/`. Este túnel selecciona un pod y puede cerrarse al desaparecer ese pod. No demuestra el balanceo entre todas las réplicas.

## Experimento · Reparación y actualización fallida

~~~bash
victima=$(k -n curso get pods -l app=portada -o jsonpath='{.items[0].metadata.name}')
k -n curso delete pod "$victima"
k -n curso get pods
k -n curso rollout status deployment/portada --timeout=120s
k -n curso patch deployment portada --type=strategic -p \
  '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","readinessProbe":{"httpGet":{"path":"/ausente-aula","port":80}}}]}}}}'
k -n curso rollout status deployment/portada --timeout=30s
~~~

La última orden debe agotar el tiempo. El nuevo pod puede estar Running sin estar Ready. Examina `k -n curso describe pods` y busca la sonda HTTP con respuesta 404. Comprueba qué réplicas anteriores continúan disponibles.

~~~bash
k -n curso rollout history deployment/portada
k -n curso rollout undo deployment/portada
k -n curso rollout status deployment/portada --timeout=120s
k -n curso get pods
~~~

**Solución.** Recuperar la plantilla previa corrige la ruta. Eliminar únicamente el pod nuevo repetiría la configuración defectuosa. Reinicia el túnel si se cerró y comprueba HTTP 200. Entrega nombres antes y después, evento de fallo y revisión recuperada. Detén el túnel y elimina solo el clúster desechable que creaste con `kind delete cluster --name aula`.

[Ampliación sobre Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/).

---

[← Anterior](15-aws-azure.md) · [Índice](README.md) · [Siguiente →](17-ansible.md)
