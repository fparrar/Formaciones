#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
if (( $# != 2 )); then
  echo 'Uso: espacio.sh RUTA UMBRAL' >&2
  exit 2
fi
ruta=$1
limite=$2
if ! [[ $limite =~ ^([0-9]|[1-9][0-9]|100)$ ]]; then
  echo 'Se requiere un entero de 0 a 100' >&2
  exit 2
fi
if ! uso=$(df -P -- "$ruta" | awk 'NR==2 {gsub(/%/,"",$5); print $5}'); then
  exit 2
fi
if ! [[ $uso =~ ^[0-9]+$ ]]; then
  echo 'Medida no disponible' >&2
  exit 2
fi
printf '%s %s%%\n' "$ruta" "$uso"
if (( uso >= limite )); then exit 1; fi
exit 0
