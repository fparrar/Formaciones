# 10. Copias, recuperación y diagnóstico

[← Anterior](09-seguridad.md) · [Índice](README.md) · [Siguiente →](11-virtualizacion.md) · 5 h

**Meta.** Recuperar una versión verificable de los datos y medir la pérdida asumida.

## Qué promete la copia

El RPO limita la antigüedad de los datos recuperados. El RTO limita cuánto tiempo puede estar interrumpido el servicio. Si la última copia consistente terminó a las 10:00 y el fallo ocurrió a las 10:40, puedes perder 40 minutos. Si vuelves a servir a las 11:05, el tiempo de recuperación fue de 25 minutos. Un objetivo de 30 minutos para ambos se cumple solo en tiempo de recuperación.

Mantén varias copias, una fuera del sistema y otra protegida frente a cambios desde la cuenta de producción. Una instantánea local ayuda a volver atrás, pero comparte riesgos con su almacenamiento. Una base de datos en uso necesita una exportación o mecanismo consistente propio. Copiar sus archivos abiertos puede mezclar instantes incompatibles.

## Laboratorio · Restaurar en paralelo

~~~bash
d=$(mktemp -d)
mkdir "$d/origen" "$d/copias" "$d/restaurado"
echo 'version=1' > "$d/origen/estado"
printf '%s\n' 'puerto=18081' > "$d/origen/web.conf"
(cd "$d/origen" && sha256sum estado web.conf) > "$d/copias/lista"
tar -C "$d/origen" -czf "$d/copias/web.tgz" estado web.conf
tar -tzf "$d/copias/web.tgz"
echo 'version=rota' > "$d/origen/estado"
(cd "$d/origen" && sha256sum -c "$d/copias/lista")
~~~

El primer control debe detectar una diferencia en estado. Inspecciona la lista del archivo antes de extraerlo. Usa solo la copia creada aquí.

~~~bash
inicio=$(date +%s)
tar -C "$d/restaurado" -xzf "$d/copias/web.tgz"
(cd "$d/restaurado" && sha256sum -c "$d/copias/lista") &&
  grep -Fx 'version=1' "$d/restaurado/estado" &&
  echo "Restauracion validada en $(( $(date +%s) - inicio )) segundos"
diff -u "$d/origen/estado" "$d/restaurado/estado"
~~~

El diff devuelve 1 al encontrar diferencias. Se conservan las dos versiones para investigar. Las sumas comprueban contenido frente a una referencia. Si alguien puede modificar tanto la copia como el manifiesto, necesitas proteger la referencia por separado. El cronómetro de la práctica excluye detección y puesta en servicio.

## Diagnóstico antes de reiniciar

~~~bash
uptime
free -h
vmstat 1 4
df -h /
df -i /
systemctl --failed
journalctl -b -p err -n 12 --no-pager
~~~

Compara la cola r de vmstat con las CPU disponibles y observa si hay intercambio sostenido en si y so. La primera muestra de vmstat resume desde el arranque. Una carga alta con CPU ociosa puede indicar tareas bloqueadas esperando E/S. En memoria mira available, pues parte de la caché se puede recuperar.

**Reto resuelto.** Si la copia diaria se ejecuta bien pero el RPO es de cuatro horas, queda un intervalo excesivo. Programa copias consistentes más frecuentes con margen para fallos y ensaya la recuperación completa. Entrega la cronología, las dos verificaciones y una prueba de aceptación para el usuario.

---

[← Anterior](09-seguridad.md) · [Índice](README.md) · [Siguiente →](11-virtualizacion.md)
