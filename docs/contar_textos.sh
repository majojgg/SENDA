#!/usr/bin/env bash
# Cuenta los literales con letras escritos dentro de los widgets, por archivo.
# Uso (desde app/):  bash ../docs/contar_textos.sh [--detalle] [archivos...]
# Sin archivos, recorre las pantallas, lib/widgets y los widgets compartidos de lib/core.
# Con --detalle imprime cada literal para revisar a mano si es un texto visible o no
# (después de migrar al ARB solo quedan códigos, nombres propios, unidades e interpolaciones).
detalle=0; [ "$1" = "--detalle" ] && { detalle=1; shift; }
literales() { grep -v "^\s*//\|^\s*///\|^import \|^export " "$1" | grep -oE "'[^'\\]*(\\\\.[^'\\]*)*'" | grep -E "[A-Za-zÁÉÍÓÚáéíóúñÑ¿¡]" | grep -vE "^'[a-z0-9_]+'$|^'[a-z]+[0-9]'$|assets/|package:|\.json|^'(GET|POST|PUT)'|^'/|wght|^'[A-Z]{2,4}-[0-9]+'$|^'[a-z_]+\.[a-z_]+'$"; }
archivos=("$@"); [ ${#archivos[@]} -eq 0 ] && archivos=($(ls lib/screens/*.dart lib/screens/*/*.dart lib/widgets/*.dart lib/core/widgets.dart lib/core/riasec.dart lib/core/formato.dart))
total=0
for f in "${archivos[@]}"; do
  n=$(literales "$f" | wc -l | tr -d ' '); total=$((total+n)); printf "%-48s %4s\n" "$f" "$n"
  [ $detalle -eq 1 ] && literales "$f" | sed 's/^/      /'
done
echo "TOTAL $total"
