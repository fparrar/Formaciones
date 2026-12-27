#!/usr/bin/env bash
set -u
temporal=$(mktemp -d) || exit 4
trap 'rm -f "$temporal/cuerpo" "$temporal/esperado"; rmdir "$temporal"' EXIT
printf 'aula-v1\n' > "$temporal/esperado"
url=http://127.0.0.1:18087/index.html
codigo=$(curl --noproxy '*' -sS --max-time 3 -o "$temporal/cuerpo" -w '%{http_code}' "$url") || exit 1
echo "HTTP $codigo"
[[ $codigo == 200 ]] || exit 2
cmp -s "$temporal/esperado" "$temporal/cuerpo" || exit 3
echo 'Version correcta'
