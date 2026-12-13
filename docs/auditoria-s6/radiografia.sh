#!/usr/bin/env bash
# Paso 1 de la auditoría S6. Uso (desde la raíz): bash docs/auditoria-s6/radiografia.sh antes|despues
out="$PWD/docs/auditoria-s6/$1"; mkdir -p "$out"; cd app
flutter analyze > "$out/00_analyze.txt" 2>&1
flutter test > "$out/00_test.txt" 2>&1
grep -rnE "Color\(0x|Colors\.|withOpacity|surfaceVariant|textScaleFactor|primarySwatch|useMaterial3: false|fontSize:" lib/ > "$out/01_tema.txt"
grep -rnE "MediaQuery\.of\(|width: [0-9]{3}|height: [0-9]{3}" lib/ > "$out/02_adaptable.txt"
grep -rnE "import 'package:http|http\.(get|post|put|delete)\(|FirebaseFirestore\.instance" lib/ > "$out/03_capas.txt"
grep -rnE "Navigator\.(push|pushNamed|pushReplacement|of)|MaterialPageRoute" lib/ > "$out/04a_navigator.txt"
grep -rnE "context\.(go|push)\('" lib/ > "$out/04b_rutas_texto.txt"
grep -rnE "context\.watch|context\.read|Provider\.of\(" lib/ > "$out/05_provider.txt"
find lib -name "*.dart" -exec wc -l {} + | sort -n | tail -6 > "$out/06_archivos_grandes.txt"
grep -rniE "api[_-]?key|password|secret|bearer [a-z0-9]" lib/ assets/ > "$out/07_sensibles.txt"
cd - >/dev/null; wc -l "$out"/*.txt
