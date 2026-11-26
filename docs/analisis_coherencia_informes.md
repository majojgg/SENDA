# Análisis de coherencia: informe de Minería de Datos vs. informe de la Fase I (Programación Móvil)

Fecha: 26-nov-2026. Se compararon el informe de Minería de Datos (entregado el 24-nov), las notas internas del proyecto y el informe de la Fase I
(`docs/informe/GA_S5_FaseI_Grupo4`). Resultado: lo que ya se corrigió en el informe de la Fase I y lo que el equipo debe decidir o aclarar.

## 1. Decisión nueva que cambia varias cosas

**Solo 2.º y 3.º de bachillerato (sin universitarios). Piloto de 20 estudiantes: 10 de 2.º y 10 de 3.º, en total.**
La app existe para que el estudiante elija bien *antes* de entrar a la universidad y no abandone la carrera después.

## 2. Diferencias encontradas

| # | Tema | Informe de Minería de Datos | Informe de la Fase I | Qué se hizo / qué falta |
|---|---|---|---|---|
| 1 | **Público** | Tres versiones distintas: «16 a 19 años; 2.º y 3.º **y primer ciclo de universidad**» (1.1), «2.º y 3.º de bachillerato (16 a 19 años)» (1.6 y Tabla 2) y «estudiantes de **16 y 17** años» (2.4) | Decía «tercero de bachillerato» en el problema y «16 a 19 años» en usuarios; el riesgo 1 proponía validar con universitarios de la UIDE | **Corregido** en la Fase I: solo 2.º y 3.º de bachillerato en problema, usuarios, alcance, riesgos y cronograma. **Falta:** el informe de Minería ya entregado dice otra cosa; si se vuelve a presentar, corregir 1.1, 1.4, 2.4 y la Tabla 14 (D1 filtra edades 16–25). El cuaderno de Colab marca `publico_senda` con 16–19 años: revisar el rango con el DECE (2.º y 3.º de bachillerato suelen tener menos de 19). |
| 2 | **Objetivo general** | «jóvenes de 16 a 19 años de Catacocha» | «estudiantes de bachillerato de la U. E. Paltas» | Fase I **ajustado** y ahora dice que busca reducir el riesgo de abandonar la carrera. |
| 3 | **Piloto / D5** | «20 conversaciones de prueba al inicio» | OE4: «al menos 20 estudiantes» | Ya concuerdan: **20 = 10 de 2.º + 10 de 3.º**. Fase I lo dice en 2.1, 2.2, OE4 y 6.2. |
| 4 | **Cronograma: Random Forest y motor de afinidad** | Sprint 5, semanas **9–10** | Semana **8** | **Corregido:** primer entrenamiento en la semana 8 y terminado en las semanas 9–10. |
| 5 | **Cronograma: panel del orientador** | Sprint 7, semanas **13–14** | Semana **12** | **Corregido:** pasó a la semana 14 junto con la alerta de apoyo. |
| 6 | **Cronograma: modo sin IA** | Hito 2 (semana **10**): cinco sesiones, radar y modo sin IA | Semana **14** | **Corregido:** modo guiado sin IA en la semana 8 y se muestra en la Fase II (semana 10). |
| 7 | **Entrevistas con el cliente** | Sprint 2 (semanas 3–4): entrevistas a actores de la U. E. Paltas | — | Concuerda: la reunión virtual fue el sábado 14-nov (semana 3). |
| 8 | **Tecnologías** | Firebase Cloud Functions (sin decidir lenguaje); estado: sin decidir | Python en las Functions y Riverpod | En las notas internas eran «sugerencias aún no decididas». **Confirmar** con el equipo que Python y Riverpod quedan decididos. |
| 9 | **Datos de «¿Dónde estudiar?»** | Tabla 13 con ejemplos verificados | `app/assets/api/ofertas.json` | Costos, semestres y distancias **coinciden**. Se ajustó UTPL Derecho a «presencial y en línea», como dice la Tabla 13. **Confirmar:** «Presencial» en UNL, IST Cariamanga y UTMACH (la Tabla 13 no lo dice) y la distancia de Cariamanga (no está en ninguna fuente nuestra; la app muestra «consultar»). |
| 10 | **Materias** | Tabla 18 (qué aporta o recibe / cómo se usa) | Tabla 7 (qué aprendieron / qué sale de eso / evidencia / responsable) | Se **adaptó** la Tabla 18 al formato pedido por el docente. «Qué ya aprendieron» se tomó del propio informe de Minería: **revisar** que coincida con lo visto en clase. |
| 11 | **Prototipo de registro** | — | — | La casilla «Tengo 18 años o más» del prototipo contradice el proyecto (hay menores). Sigue pendiente de corregir en el diseño (no afecta a las pantallas de la Fase I). |

## 3. Lo que ya concuerda (no hubo que tocar)

- Problema y cifras: deserción 20,46 %, DECE 1 por 450 (llegó a 1 por 1300), cobertura 54,4 %, población de Paltas, Loja a ~85 km / 1 h 50 min / USD 3 a 11.
- Las cinco sesiones (incluidos los mini retos en la sesión 5), el modelo RIASEC y la fórmula de afinidad.
- Las cinco fuentes de datos (D1 a D5) con sus volúmenes, las metas (silueta > 0,25; F1 macro > 0,80; top 3 ≥ 40 %; recall 100 %; utilidad ≥ 70 %) y la arquitectura (Flutter + Firebase, Claude Haiku, la app no llama directo a la IA).
- Roles del equipo, hitos con docentes (semanas 5, 10 y 16), alcance (iPhone, publicación abierta, panel web: fuera) y marco legal (LOPDP art. 21, consentimiento del representante).

## 4. Pendiente por confirmar con el plantel

- Nombre completo y título profesional de la psicóloga María Estrella.
- Cuántos profesionales tiene hoy el DECE y cuántos estudiantes de 2.º y 3.º hay este año lectivo.
- Rango de edad real de los 20 estudiantes del piloto.
- La información que el plantel aún debe entregar (formato del test actual, destinos universitarios, n.º de bachilleres por año).
