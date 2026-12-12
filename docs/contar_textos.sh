#!/usr/bin/env bash
# Cuenta los textos escritos dentro de los widgets (literales con letras), por archivo.
# Uso (desde app/):  bash ../docs/contar_textos.sh lib/screens/maria/mis_carreras_screen.dart ...
# Sin argumentos, recorre las pantallas, lib/widgets y los widgets compartidos de lib/core.
contar() { grep -v "^\s*//\|^\s*///\|^import " "$1" | grep -oE "'[^'\\]*(\\\\.[^'\\]*)*'" | grep -E "[A-Za-zÁÉÍÓÚáéíóúñÑ¿¡]" | grep -vE "^'[a-z0-9_]+'$|^'[a-z]+[0-9]'$|assets/|package:|\.json|^'(GET|POST|PUT)'|^'/|wght|^'[A-Z]{2,4}-[0-9]+'$|^'[a-z_]+\.[a-z_]+'$" | wc -l; }
archivos=("$@"); [ ${#archivos[@]} -eq 0 ] && archivos=($(ls lib/screens/*.dart lib/screens/*/*.dart lib/widgets/*.dart lib/core/widgets.dart lib/core/riasec.dart lib/core/formato.dart))
total=0
for f in "${archivos[@]}"; do n=$(contar "$f"); total=$((total+n)); printf "%-48s %4s\n" "$f" "$n"; done
echo "TOTAL $total"
