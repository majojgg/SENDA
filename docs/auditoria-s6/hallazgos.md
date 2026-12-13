# Auditoría S6 · Grupo 5 · Hallazgos verificados

- Antes: commit `b38ba13` (rama `main`). Después: rama `auditoria-s6`.
- Pruebas visuales: iPhone 18 Pro (simulador) y iPad A16 (simulador). No se usó teléfono físico.
- Salidas de comandos: `antes/` y `despues/`. Se repiten con `bash docs/auditoria-s6/radiografia.sh antes|despues`.
- Reporte original de la IA: `ia_auditor.md`.

## Antes y después

| Medida | Antes | Después |
|---|---|---|
| Advertencias de flutter analyze | 0 | 0 |
| Pruebas en verde | 106 | 115 |
| Eje 1 (colores, fontSize) | 24 líneas | 24 líneas (casi todas son el archivo del tema) |
| Eje 2 (medidas fijas) | 3 | 3 |
| Eje 3 (http / Firebase) | 3 (todas en services/) | 3 |
| Eje 4 (Navigator) | 10 | 10 (pendiente, issue #8) |
| Eje 4 (rutas como texto) | 0 | 0 |
| Eje 5 (watch / read) | 0 | 6 |
| Eje 7 (datos sensibles) | 0 | 0 |

Los grep de los ejes 1, 2 y 4 no bajan: los defectos corregidos eran de contraste y de desbordamiento, que un grep no detecta.
