# Paso 2 · Auditor IA de solo lectura

IA y modelo: **Claude Sonnet 5.5 (Claude Code)**, con el prompt de la tarea y los 7 ejes. La auditoría de las tres partes
se corrió en una sola sesión y en la computadora de Steven. Commit auditado: `b38ba13`. No se modificó código durante el análisis.
Esto es el reporte tal como salió, antes de verificar. La clasificación está en `hallazgos.md`.

## Parte de María Guanca (maria/mis_carreras_screen.dart, maria/ficha_carrera_screen.dart)

| Eje | Severidad | Archivo y línea | Qué está mal y por qué | Cómo corregirlo | Confianza / qué comprobar |
|---|---|---|---|---|---|
| 2 | Alta | mis_carreras_screen.dart:177-190 | Título y etiqueta en un Row; con letra grande la etiqueta se lleva el ancho y el título queda en una columna de letras | Usar Wrap | Alta · letra al máximo |
| 2 | Alta | mis_carreras_screen.dart (build) y core/widgets.dart:193 | El encabezado no se desplaza y en horizontal tapa la pantalla | Limitar la escala del encabezado | Media · girar con letra grande |
| 2 | Media | ficha_carrera_screen.dart:279 | maxLines 1 con puntos suspensivos puede cortar «Por definir» | Quitar maxLines | Baja · letra grande |
| 3 | Media | mis_carreras_screen.dart:34,47 · ficha:33,46 | El State crea el servicio, pide datos y decide estados | View model con ChangeNotifier | Alta · leer el código |
| 4 | Media | mis_carreras_screen.dart:287-288 | Navigator.push con MaterialPageRoute; no hay router.dart | go_router con ruta /carreras/:id | Alta · grep |
| 4 | Alta | ficha_carrera_screen.dart:21 | Un id que no existe podría romper la pantalla | Estado «no encontrado» | Baja · abrir un id inexistente |
| 1 | Media | mis_carreras_screen.dart:238,259,260 | Colors.transparent escrito a mano | Tomarlo del tema | Media |
| 1 | Baja | ficha_carrera_screen.dart:205 | primary sobre primaryContainer | onPrimaryContainer | Media · medir contraste |

## Parte de Aurora Zhuma (aurora/sesion_tutor_screen.dart, aurora/mini_retos_screen.dart)

| Eje | Severidad | Archivo y línea | Qué está mal y por qué | Cómo corregirlo | Confianza / qué comprobar |
|---|---|---|---|---|---|
| 2 | Alta | sesion_tutor_screen.dart:158 | El umbral de 560 no considera el tamaño de letra; el encabezado fijo desborda | Escalar el umbral con la letra | Alta · letra al máximo |
| 1 | Media | sesion_tutor_screen.dart:545 | error sobre errorContainer no es el color «on» del fondo | onErrorContainer | Alta · medir contraste |
| 2 | Media | mini_retos_screen.dart:275 | Ancho fijo de 104 parte los nombres RIASEC | Nombre arriba de la barra | Alta · letra grande |
| 2 | Media | sesion_tutor_screen.dart:403 | MediaQuery del ancho total para la burbuja; en tableta quedaría enorme | LayoutBuilder | Baja · tableta |
| 3 | Media | sesion_tutor_screen.dart:26 (archivo de 556 líneas) | Vista, estado y lógica de envío en un solo archivo | View model y widgets aparte | Alta · wc -l |
| 3 | Media | mini_retos_screen.dart:33,51 | El State crea el servicio y suma el flujo de retos | View model | Alta |
| 5 | Baja | ambos archivos | No usan Provider | ChangeNotifierProvider | Alta · grep |

## Parte de Steven Chininin (inicio, steven/, widgets/)

| Eje | Severidad | Archivo y línea | Qué está mal y por qué | Cómo corregirlo | Confianza / qué comprobar |
|---|---|---|---|---|---|
| 2 | Alta | inicio_demo_screen.dart:71 | NavigationRail sin desplazamiento: en horizontal con letra grande se desborda | scrollable: true | Alta · girar con letra grande |
| 1 | Media | widgets/boton_guardar.dart:36,45 · tarjeta_oferta.dart:92 · oferta_comun.dart:44 | primary sobre primaryContainer (texto) | onPrimaryContainer | Alta · medir contraste |
| 3, 5 | Media | donde_estudiar_screen.dart:32,49,81 | El State pide la lista, maneja errores y reemplaza ofertas; no hay ChangeNotifier | View model + Provider | Alta |
| 6 | Media | test/ | No hay prueba de un view model con repositorio falso (no hay view models) | Crear view model y probarlo | Alta |
| 4 | Media | donde_estudiar_screen.dart:71 · detalle_oferta_screen.dart:89 | Navigator.push; en iOS el gesto atrás se bloquea después de guardar | go_router | Media · probar en iPhone |
| 2 | Media | donde_estudiar_screen.dart:183 | Ancho fijo de 340 puede desbordar | Usar flex | Baja |
| 2 | Media | widgets/panel_filtros.dart:140 | Con letra grande el rótulo del presupuesto queda partido | Wrap | Alta · letra al máximo |
| 1 | Media | core/tema.dart:11,26 | fontSize escrito a mano en vez de textTheme | Usar textTheme | Media |

## Ejes comunes

| Eje | Resultado |
|---|---|
| 4 | No hay login, redirect, refreshListenable ni errorBuilder porque la app no usa go_router ni tiene pantallas privadas todavía |
| 7 | Sin claves, contraseñas ni tokens en lib/ ni en assets/ |

## Plan propuesto (un commit por defecto)

1. Riel de Inicio · 2. Chat del tutor · 3. Mis carreras · 4. Contraste de Steven · 5. Contraste de Aurora · 6. View model de «¿Dónde estudiar?» con prueba · 7. go_router.
