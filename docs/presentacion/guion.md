# Guion de la presentación · Senda · Fase I (grupo 4)

Tiempo total aproximado: **10 minutos**. Habla cada integrante en su parte; no se lee: se cuenta con las propias palabras usando estas ideas.

Cómo usar la presentación: abrir `docs/presentacion/index.html` (doble clic) o el enlace publicado. Flechas ← → para avanzar, **N** muestra este guion dentro de la presentación y **F** pone pantalla completa. En la diapositiva 8 se puede cambiar entre María, Aurora y Steven y entre los 4 estados de la pantalla.

## Reparto

| Quién | Diapositivas | Tiempo aprox. |
|---|---|---|
| María | 1 Portada, 2 El problema, 3 La solución, 9 Reparto y cronograma, y su pantalla en la 8 | 3:00 + 0:45 |
| Aurora | 4 Datos y modelo de IA, 7 Integración con las materias, 10 Riesgos y próximos pasos, y su pantalla en la 8 | 2:55 + 0:45 |
| Steven | 5 Arquitectura, 6 Base de datos, y su pantalla en la 8 | 1:45 + 0:45 |

Nota: Steven habla menos tiempo porque su parte técnica es la más densa; si el docente pregunta más por el backend, él responde.


## 1. Portada (0:30)

**María:** Buenas tardes. Somos el grupo 4: María Guanca, Aurora Zhuma y Steven Chininin. Presentamos Senda, una app para que los estudiantes de segundo y tercero de bachillerato de Catacocha elijan su carrera con información. Nuestro cliente es la Unidad Educativa Paltas, a través de su DECE. El proyecto junta las seis materias del nivel, y hoy lo explicamos desde Programación Móvil, mostrando la pantalla que cada uno construyó.

## 2. El problema (0:50)

**María:** Elegir mal la carrera cuesta. En Ecuador, el 20,46 % de los universitarios abandonó su carrera en 2023. La orientación en los colegios fiscales no alcanza: la norma dice un profesional del DECE por cada 450 estudiantes, pero se llegó a uno por cada 1300. Y en Catacocha, equivocarse también significa pagar transporte: Loja está a 85 kilómetros, casi dos horas en bus. En la Unidad Educativa Paltas hay 929 estudiantes. Nos reunimos por Zoom el 14 de noviembre con el rector y la psicóloga María Estrella, del DECE, que hoy se coordina con un grupo de WhatsApp y reuniones.

## 3. La solución (0:50)

**María:** Senda funciona en cinco sesiones con Brote, un tutor de inteligencia artificial que hace una pregunta a la vez. Con las respuestas arma el perfil con el modelo RIASEC, recomienda tres carreras con su porcentaje de afinidad y muestra dónde estudiarlas, con costo y distancia. Si el estudiante escribe frases de tristeza o ansiedad, no diagnostica: lo deriva al DECE. Tenemos cuatro tipos de usuario. Quedan fuera el diagnóstico psicológico, el iPhone y los universitarios: el piloto es con 20 estudiantes, diez de segundo y diez de tercero.

## 4. Datos y modelo de IA (1:15)

**Aurora:** Yo explico los datos y el modelo. Usamos tres modelos: un Random Forest que estima el perfil dominante aunque las respuestas estén incompletas, un recomendador por similitud de coseno que da el top 3 y filtra por presupuesto, y un clasificador de texto que detecta frases de riesgo. No basta un if, porque el perfil depende de 48 respuestas que se combinan. Los datos son 145 828 respuestas reales al test RIASEC, unas 900 ocupaciones de O*NET, la oferta de SENESCYT, nuestro dataset de instituciones cercanas y las respuestas de los 20 estudiantes del piloto, con consentimiento y anónimas. Entrenamos en Google Colab con scikit-learn; la meta es un F1 mayor a 0,80, y todavía son metas, no resultados. La app lo usa por una API, no dentro del teléfono.

## 5. Arquitectura e infraestructura (1:15)

**Steven:** Yo explico la arquitectura. La app Flutter nunca habla directo con la inteligencia artificial: llama a nuestras Cloud Functions en Firebase, que guardan la clave de Claude, borran nombres, teléfonos y correos y envían solo texto anónimo. Las funciones también cargan los modelos y leen y escriben en Firestore. Elegimos Firebase porque no hay que administrar servidores, tiene cuota gratuita y el SDK para Flutter es oficial. Hoy no hay backend desplegado: las pantallas usan una API simulada, y en la semana 9 lo desplegamos en la nube. Usamos Claude y no Gemini porque los términos de Gemini no permiten apps para menores de 18 años.

## 6. Base de datos (0:30)

**Steven:** En Firestore tenemos cinco colecciones: usuarios, sesiones con sus mensajes, perfiles, ofertas y alertas. Guardamos un código de usuario, nunca el nombre junto a las respuestas. Un usuario tiene varias sesiones y un perfil, las alertas apuntan a la sesión, y el perfil se relaciona con las ofertas por su top 3. Así cumplimos la ley de protección de datos personales.

## 7. Integración con las materias (0:50)

**Aurora:** Este proyecto junta seis materias. Minería de Datos pone el proceso KDD y los datos. Inteligencia Artificial, el tutor Brote. Estructura de Datos, una tabla hash para buscar fichas, un heap para el top 3 y un grafo de carreras parecidas. Ingeniería de Software, las historias de usuario y los contratos de la API. Redes, la clasificación de los datos por sensibilidad. Y Programación Móvil, la app: las pantallas, la API simulada y el radar con fl_chart. En cada una marcamos en qué semana aporta.

## 8. Demo (2:15)

**María:** Mi pantalla es Mis carreras. Consume el perfil del estudiante y muestra el radar RIASEC y el top 3 con su afinidad. Mientras carga hay un indicador; si falla la conexión, un mensaje con Reintentar; si todavía no completa una sesión, le pide empezar; y con datos, el radar y las tarjetas. Los datos son de ejemplo del prototipo.

**Aurora:** La mía es la sesión con el tutor. Brote pregunta y el estudiante responde escribiendo o tocando una opción. Mientras espera aparece Brote está escribiendo; si falla, una burbuja con Reintentar que no pierde el mensaje; la primera vez, un saludo inicial. Siempre avisa que es una IA y que solo llega texto anónimo.

**Steven:** Mi pantalla es ¿Dónde estudiar?. Filtra por carrera, presupuesto, tipo de institución y modalidad, ordenadas por distancia desde Catacocha, con el costo por semestre y de toda la carrera. Los datos salen de nuestro dataset de noviembre de 2026; lo que no se publica aparece como consultar. Carga con esqueleto, error sin conexión y vacío si nada cabe en el presupuesto.

## 9. Reparto y cronograma (0:50)

**María:** Repartimos así: yo lidero la app y Estructura de Datos; Aurora, Inteligencia Artificial y Minería de Datos; Steven, Ingeniería de Software, Redes y el backend. El cronograma va de la semana 6 al 8 de febrero. Los hitos: Fase II en la semana 10, con la app conectada al backend; Riverpod y pruebas en la 13; IA en la app y análisis de protección de datos en la 14; Google Play en prueba interna en la 15; y entrega final en la 16. Con Navidad y Año Nuevo, dejamos lo fuerte terminado hasta el 23 de diciembre.

## 10. Riesgos y próximos pasos (0:50)

**Aurora:** Tres riesgos nos preocupan. Que el plantel no autorice a tiempo las pruebas con menores: pedimos la autorización en la semana 8 y, si no llega, seguimos con conversaciones ficticias. Que el modelo no llegue a F1 0,80: volvemos a la transformación de datos y revisamos con el DECE. Y que alguien se atrase o falle un servicio: revisamos cada semana, hay suplentes y, si falla la IA, la app pasa al modo sin IA. Lo que viene es la navegación entre pantallas, el dataset D4 completo y el backend local. Senda no elige por ti: te ayuda a elegir. Gracias.
