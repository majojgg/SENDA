# CLAUDE.md — Proyecto integrador SENDA (UIDE Loja)

> **Para Claude Code:** este archivo resume TODO el contexto del proyecto "Senda", tal como quedó en el informe, las diapositivas y el guion que el equipo ya entregó y defendió en Minería de Datos (24-nov-2026). Úsalo como fuente de verdad. Si hay otros archivos en la carpeta (informe PDF, pantallas del prototipo), léelos también. **No contradigas nada de lo que está aquí** sin avisar primero, porque ya fue presentado al docente.

---

## 0. Reglas para trabajar en este proyecto

1. **Responde en español sencillo.** El equipo prefiere explicaciones claras, sin siglas sin explicar. Si usas una sigla, explícala entre paréntesis la primera vez.
2. **Todo debe ser real, verificable y defendible.**
   - No inventes cifras, fuentes, citas ni funcionalidades.
   - Si algo es de ejemplo o estimado, dilo explícitamente ("ejemplo del prototipo", "estimado").
3. **Coherencia obligatoria:**
   - nombre **SENDA** (nunca "Rumbo", el nombre viejo);
   - mascota **Brote**;
   - público: **2.º y 3.º de bachillerato** (decisión del 26-nov-2026; sin estudiantes universitarios). El rango de edad exacto se confirma con el DECE (antes decía 16 a 19 años);
   - IA **Claude (Anthropic)**, **no Gemini**;
   - **Flutter + Firebase**;
   - colegio piloto **Unidad Educativa Paltas** (Catacocha).
4. **La app orienta, no diagnostica y no decide.** Nunca diseñes algo que dé diagnósticos psicológicos o que decida por el estudiante.
5. **Privacidad primero:**
   - nunca nombres reales en la IA ni en la base de datos (usar códigos);
   - en desarrollo, solo **datos ficticios**.
6. Antes de cambios grandes, explica el plan en pocas líneas.

---

## 0.1 Decisiones recientes del equipo (26-nov-2026) — tienen prioridad sobre el resto del archivo

- **Público:** solo **2.º y 3.º de bachillerato** de la U. E. Paltas. **No** se trabaja con estudiantes universitarios (la app es para que elijan bien *antes* y no abandonen la carrera después). Donde este archivo, el informe de Minería de Datos o las diapositivas digan «16 a 19 años» o «primer ciclo de universidad», vale esta decisión.
- **Piloto:** **20 estudiantes: 10 de 2.º y 10 de 3.º de bachillerato**, en total (no 10 por paralelo).
- **Reunión con el cliente:** sábado **14-nov-2026**, virtual, con el rector (Lcdo. Luis Alberto González Pardo) y la psicóloga **María Estrella** (DECE). El DECE usa un grupo de WhatsApp y hace reuniones de vez en cuando. Aún sin confirmar: n.º de profesionales del DECE y n.º de estudiantes de 2.º y 3.º este año lectivo.
- **Fase I (Programación Móvil):** **2 pantallas por integrante** en `app/lib/screens/{maria,aurora,steven}` con API simulada.
- **Grupo n.º 4.**

## 1. Datos generales

| Campo | Detalle |
|---|---|
| Proyecto | **Senda: orientación vocacional con minería de datos para jóvenes de Catacocha** |
| Universidad | Universidad Internacional del Ecuador (UIDE), **Sede Loja** |
| Carrera y nivel | Ingeniería en Tecnologías de la Información · **5.º semestre**, paralelo **"A"** |
| Integrantes | **María Guanca** · **Aurora Zhuma** · **Steven Chininin** |
| Población objetivo | Estudiantes de **2.º y 3.º de bachillerato** (decisión del 26-nov-2026: **sin universitarios**; antes decía «16 a 19 años, 2.º y 3.º y primer ciclo de universidad»). Piloto: **20 estudiantes, 10 de 2.º y 10 de 3.º**, tomados de todos los paralelos |
| Zona | **Catacocha**, cabecera del cantón **Paltas**, provincia de **Loja** (zona rural, Ecuador) |
| Institución piloto | **Unidad Educativa Paltas**: fiscal, Educación General Básica (EGB) y Bachillerato, **929 estudiantes y 56 docentes** |
| Producto | App **Android en Flutter** con tutor de IA, perfil RIASEC, top 3 de carreras, universidades cercanas con costos y alerta de apoyo |
| Lema | **"Senda no elige por ti: te ayuda a elegir."** |

### Proyecto integrador: 6 materias del nivel

| Materia | Docente | Qué aporta o usa en Senda |
|---|---|---|
| **Minería de Datos** (la base) | Mgtr. Byron Jaramillo | Proceso KDD sobre D1–D5: perfiles RIASEC, clústeres, modelo de clasificación, motor de afinidad, dataset de instituciones cercanas y análisis de texto |
| Inteligencia Artificial | Milton Palacios | El tutor con Claude adapta sus preguntas al perfil que se va formando y explica las recomendaciones |
| Estructura de Datos | Charlie Cárdenas | **Tabla hash** para buscar fichas de carrera en O(1), **heap** (cola de prioridad) para el top 3, **grafo** de carreras parecidas recorrido con **BFS** |
| Ingeniería de Software | Charlie Cárdenas | Contratos de la API, diagramas UML, pruebas del cálculo de afinidad |
| **Programación Móvil** | **Richard Armijos** | Radar con **fl_chart**, pantalla **"Mis carreras"** y módulo **"¿Dónde estudiar?"**; recibe puntajes R-I-A-S-E-C, top 3, costos y distancias |
| Gestión y Seguridad en Redes | Juan Sanmartín | Clasificación de datos por sensibilidad; ACL, VPN IPsec y registro Syslog de la red del orientador |

### Roles del equipo

| Integrante | Rol | Responsabilidades |
|---|---|---|
| **María Guanca** | Líder de la app | Pantallas en Flutter, manejo de estado, consumo de APIs, notificaciones, estructuras de datos en la app, publicación de prueba |
| **Aurora Zhuma** | Líder de IA y datos; relación con el cliente | Comportamiento del tutor, modelo RIASEC, datasets y análisis de Minería de Datos; contacto con el DECE y Bienestar Estudiantil |
| **Steven Chininin** | Líder de backend y seguridad; Scrum Master | Backend y API de Senda, base de datos, topología de Redes, tablero Scrum, documentación |

Los tres programan. El rol indica de qué responde cada uno.

---

## 2. Problema y justificación (cifras verificadas, con fuente)

- **Deserción universitaria en Ecuador: 20,46 % en 2023**, según un estudio de SENESCYT (Teleamazonas, 2023). Equivale a "1 de cada 5" y a más de **158 700 jóvenes al año** (Cornejo Espinoza, 2025, Diario Expreso). Se relaciona con elegir carreras que no coinciden con los intereses.
- **Orientación insuficiente en colegios fiscales.**
  - La norma fija **1 profesional del DECE por cada 450 estudiantes**, pero llegó a haber **1 por cada 1300** (Beltrán, 2023, Primicias). DECE = Departamento de Consejería Estudiantil, el psicólogo del colegio.
  - Entre nov-2024 y nov-2025 se contrataron más de 2460 profesionales, hasta llegar a 5451. La cobertura subió del **29 % al 54,4 %** de instituciones fiscales (El Diario, 2025), así que casi la mitad sigue sin DECE.
- **Población:** el cantón Paltas bajó de **33 751 habitantes (1990) a 22 841 (2022)**. En 2022 la ciudad de Catacocha tenía 7831 y la parroquia 12 129 (INEC, vía City Population, 2023). Muchos jóvenes migran.
- **Distancias:**
  - Catacocha–Loja: **~85–95 km**, bus de **1 h 50 min**, **USD 3 a 11** por trayecto.
  - Catacocha–Machala: **155,7 km**, bus de **3 h 6 min**, **USD 8 a 21** (Rome2Rio, 2026).
- **Por qué Senda:**
  - Los tests genéricos no explican el porqué.
  - Las charlas de admisiones muestran solo una institución y no conocen la realidad económica del estudiante.
  - Senda escucha a cada estudiante, usa el modelo RIASEC y le dice **qué estudiar, dónde y cuánto cuesta**.

---

## 3. Objetivos y alcance

**Objetivo general:** desarrollar una app móvil que, mediante sesiones guiadas con un tutor de IA y modelos de minería de datos, ayude a los estudiantes de 2.º y 3.º de bachillerato de Catacocha a construir su perfil vocacional y elegir con información una carrera viable según sus intereses, su presupuesto y la oferta académica cercana, para reducir el riesgo de que la abandonen.

**Objetivos específicos (Minería de Datos):**
1. Integrar 5 fuentes reales (D1–D5) con su diccionario de datos.
2. Hacer el análisis exploratorio y el preprocesamiento de D1, conservando solo respuestas válidas.
3. Agrupar perfiles con K-means, con una silueta mayor a 0,25.
4. Entrenar un Random Forest que prediga el perfil dominante, con un F1 macro mayor a 0,80.
5. Generar el top 3 por similitud de coseno, filtrado por presupuesto y modalidad.
6. Analizar el texto libre: señales vocacionales y frases de riesgo, con un recall del 100 %.

**Alcance del semestre (semana 16):**

| Incluido | Fuera de alcance |
|---|---|
| Registro con consentimiento informado; para menores, consentimiento del representante legal | Diagnóstico psicológico de cualquier tipo |
| Cinco sesiones con el tutor | **Versión para iPhone** (solo Android este semestre) |
| Perfil RIASEC en radar y top 3 con afinidad y explicación | Publicación abierta en Google Play (se llega a **prueba interna**) |
| Módulo "¿Dónde estudiar?" (carrera, modalidad, costo por semestre, distancia) | Todas las instituciones del país (se empieza con la provincia de Loja) |
| Alerta de apoyo que deriva al DECE o a Bienestar Estudiantil | Trámites de inscripción o becas dentro de la app |
| Panel básico para el orientador con los perfiles de quienes dieron permiso | Panel web completo con reportes |

---

## 4. Cómo funciona la app

### 4.1 El tutor "Brote" (socrático)
- **Brote** es la mascota: un brote de planta 3D, blanco con hojitas verdes. Representa al estudiante que empieza a crecer y elegir su camino.
- Es un tutor **socrático**: hace **una pregunta a la vez** y no da respuestas, para que el estudiante reflexione.
- Técnicamente es **Claude Haiku** (Anthropic) con un *system prompt* que define su personalidad y sus reglas. "Socrático" **no es otro modelo**: son las instrucciones.
- **Modo guiado sin IA:** si no hay conexión o falla la API, el tutor sigue con preguntas de opción múltiple ya preparadas. En el prototipo aparece como "Modo guiado sin IA · elige una opción".

### 4.2 Las 5 sesiones

| Sesión | Dimensión | Ejemplo de pregunta | Uso en el análisis |
|---|---|---|---|
| 1 | Gustos y hobbies | ¿Qué haces en tu tiempo libre sin que nadie te lo pida? | Señales RIASEC |
| 1 | Experiencias | ¿Has ayudado en el trabajo de tu familia, en la finca, en un negocio o en tu comunidad? | Señales RIASEC (agro, comercio, servicio) |
| 2 | Materias y habilidades | ¿Qué materias disfrutas? ¿En qué te piden ayuda tus compañeros? | Señales RIASEC |
| 2 | Personas que admira | ¿A quién admiras y por qué? ¿Qué trabajo hace? | Señales RIASEC y explicación personalizada |
| 3 | Sueños y metas | ¿Qué te gustaría lograr? ¿Cómo te ves en cinco o diez años? | Señales RIASEC y explicación de la recomendación |
| 4 | Valores y estilo de vida | ¿Prefieres oficina, campo o trabajar con personas? ¿Qué importa más: ayudar, crear, ganar o estabilidad? | Señales RIASEC y desempate entre carreras |
| 4 | Dudas e inquietudes | ¿Qué te preocupa de elegir carrera? ¿Sientes presión de alguien? | **Alerta de apoyo** y derivación al DECE |
| 5 | Mi realidad para estudiar | ¿Puedes mudarte a Loja o prefieres a distancia? ¿Cuánto podría pagar tu familia por semestre? ¿Necesitas trabajar mientras estudias? | **Filtro** de presupuesto, modalidad y distancia |
| 5 | Mini retos de profesiones | Situaciones cortas de un día de trabajo para elegir cómo actuarías | Confirmación del perfil RIASEC |

### 4.3 Modelo RIASEC (Holland, 1997)

| Tipo | Prefiere | Carreras ejemplo |
|---|---|---|
| R – Realista | Actividades técnicas, manuales, al aire libre | Agronomía, Ingeniería Civil |
| I – Investigador | Ciencia, análisis, investigación | Medicina, Biología |
| A – Artístico | Creatividad y expresión | Arquitectura, Diseño Gráfico |
| S – Social | Ayudar, enseñar, cuidar | Psicología, Educación |
| E – Emprendedor | Liderar, persuadir, negociar | Administración, Derecho |
| C – Convencional | Orden, datos, procedimientos | Contabilidad, Finanzas |

### 4.4 Recomendación
- `afinidad(e, c) = 100 × (pₑ · p_c) / (‖pₑ‖ ‖p_c‖)`, donde pₑ y p_c son los vectores de 6 puntajes del estudiante y de la carrera.
- Luego se **filtra** por presupuesto y modalidad, y un **heap** devuelve las **3 carreras** con mayor afinidad, cada una con institución, costo y distancia desde Catacocha.
- **Módulo "¿Dónde estudiar?":** para cada carrera del top 3 muestra las instituciones que la ofrecen, **ordenadas por distancia** desde Catacocha, con tipo (pública o particular), modalidad, costo por semestre y **costo estimado de la carrera**. Se puede filtrar por presupuesto, pública/particular y modalidad.
  - `costo estimado = costo por semestre × número de semestres`
  - Solo colegiatura: **no incluye** transporte, vivienda ni materiales.
  - Como referencia, muestra el costo de un viaje en bus desde Catacocha.
  - Públicas = USD 0 de colegiatura (Constitución, art. 356).
- **Alerta de apoyo:** si el texto contiene señales de tristeza, ansiedad o riesgo, **no diagnostica**. Recomienda hablar con el psicólogo del colegio y avisa al DECE, según el consentimiento.

### 4.5 Flujo en producción
Estudiante responde en la app → **Cloud Functions** anonimiza el texto → el modelo actualiza su perfil y **Claude** genera la siguiente pregunta → el motor de afinidad compara con las carreras de D4 y aplica el filtro de presupuesto → el **heap** devuelve el top 3 → **Firestore** guarda el avance → la app muestra el radar, las carreras, las instituciones, sus costos y la distancia.

---

## 5. Arquitectura técnica

| Capa | Tecnología | Detalle |
|---|---|---|
| App | **Flutter** (Android este semestre) | Radar con **fl_chart**; pantallas descritas en §7 |
| Backend | **Firebase Cloud Functions** (sin servidor) | **La app nunca llama directo a la IA.** El backend guarda la clave de la API, **quita nombres, correos y teléfonos** y envía **solo texto anónimo** |
| Base de datos | **Cloud Firestore** | Guarda **códigos** de estudiante (p. ej., `EST-0231`), nunca nombres |
| IA del tutor | **API de Claude, modelo Haiku** (bajo costo, rápido) | *System prompt* de tutor socrático; límite de mensajes por estudiante |
| Desarrollo y pruebas | **Groq** (modelos abiertos, plan gratuito) | Solo con **datos ficticios** |
| Modelos de minería | Python (scikit-learn) en Google Colab | Se exportan como **.pkl** y tablas de perfiles en **JSON** que consume el backend |
| Versionado | GitHub + GitHub Actions | Pruebas automáticas |

**Por qué Claude y no Gemini:**
- Los términos adicionales de la API de Gemini (Google, 2024) exigen tener 18 años y **prohíben usarla en apps dirigidas a menores de 18** o que probablemente usen menores.
- La política de Anthropic **permite** integrar Claude en productos para menores si la organización pone **salvaguardas** y avisa al usuario de que habla con una IA.
- Haiku se eligió por ser **rápido y de bajo costo**, ideal para muchas conversaciones cortas. Sonnet queda como opción si hiciera falta más calidad.

> **Sugerencias (aún no decididas, confirmar con el equipo):** paquetes `firebase_core`, `cloud_firestore`, `cloud_functions`, `firebase_auth` (registro anónimo o con correo), `fl_chart` (radar); un manejador de estado como Provider o Riverpod; Cloud Functions en Node.js o Python. Para las estructuras de datos en la app: `Map` como tabla hash de fichas, cola de prioridad para el top 3, grafo de carreras similares con BFS.

---

## 6. Legal y ética (obligatorio en el diseño)

- **LOPDP** (Ley Orgánica de Protección de Datos Personales del Ecuador, 2021), **art. 21:**
  - Niñas, niños y adolescentes tienen derecho a **no ser objeto de decisiones basadas única o parcialmente en valoraciones automatizadas** → Senda **orienta, no decide**.
  - No se tratan datos de menores sin **autorización expresa del titular o de su representante legal**.
  - Desde los **15 años**, el adolescente puede dar su **consentimiento explícito** si se le explican claramente los fines.
- **En Senda:**
  - se pide el consentimiento del estudiante **y** la firma del **representante legal** si es menor;
  - debe haber un botón para **borrar sus datos**;
  - se avisa que el usuario habla con una IA.
- **Datos anonimizados:** la LOPDP no se aplica a datos anonimizados mientras no se pueda identificar al titular. Por eso se usan códigos, y la lista que une nombre y código queda **solo con el DECE**.
- **Minimizar datos:**
  - **sin** cédula, dirección, teléfono, fotos ni diagnósticos de salud mental;
  - las preguntas sobre emociones solo sirven para **derivar**, no se guardan como diagnóstico.
- **Recolección en la U. E. Paltas:**
  1. oficio de la UIDE al rector (y consultar si hace falta autorización de la Dirección Distrital del Ministerio de Educación);
  2. coordinación con el DECE;
  3. consentimiento firmado (estudiante y representante);
  4. derecho a retirarse y a borrar los datos.

---

## 7. Diseño de la app (prototipo existente)

**Pantallas del prototipo** (en el PDF "Senda – Pantallas"):

1. **Bienvenida:** Brote grande en un círculo verde; "SENDA – Encuentra tu camino. Brote te acompaña en cada paso"; botones "¡Empezar mi senda!" y "Ya tengo una cuenta".
2. **Registro:** Brote pregunta "¡Hola! ¿Cómo te llamas?"; campos de nombre, correo y contraseña (mín. 8 caracteres); casillas de edad y de "Acepto el uso de mis datos"; aviso "A la IA solo llega texto anónimo. Puedes borrar tus datos cuando quieras"; botón "Crear cuenta".
   - ⚠️ **CORRECCIÓN PENDIENTE:** la casilla dice *"Tengo 18 años o más · Por ahora SENDA es solo para mayores de edad"*. Eso **contradice el proyecto** (16–19 años). Debe cambiarse por algo como *"Soy menor de 18 y tengo autorización de mi representante"*, más un flujo de consentimiento del representante.
3. **Inicio (Senda):**
   - saludo "¡Hola, Daniela!" con el tema del día y el progreso de sesiones (hojitas: "Brote crece con cada sesión · 3 de 5");
   - gamificación: racha 🔥 4 y estrellas ⭐ 270;
   - tarjeta "Reto rápido +5 XP" ("¿Qué preferirías hacer un sábado libre?");
   - camino "Tu senda" con las sesiones completadas.
4. **Brote (sesión con el tutor):** "Sesión 4 de 5 · Valores y estilo de vida"; mensajes de Brote; opciones de respuesta ("Con personas", "Con ideas", "Creando con mis manos"); aviso de "Modo guiado sin IA".
5. **Perfil RIASEC:** "Eres más investigador"; radar de 6 ejes; tarjetas con barras por tipo (en el ejemplo: R 24, I 59, A 49, S 53, E 30, C 19), con etiquetas "Top"; "3 de 5 sesiones".
6. **Carreras que van contigo** (preliminar): Arquitectura 89 %, Psicología 81 %, Ingeniería Ambiental 76 %, cada una con semestres y "Brote dice por qué".
7. **Ficha de carrera:** Arquitectura #1; tarjetas de 89 % de afinidad, 10 semestres y perfil ideal A-I-S; "Brote dice: por qué para ti"; "Qué se estudia"; "Dónde se estudia en Loja" (UIDE – Campus Loja).

> Los datos de las pantallas (Daniela, porcentajes, Arquitectura en UIDE Loja) son **de ejemplo** del prototipo, no datos reales verificados.

**Barra inferior:** Senda · Brote · Perfil · Carreras.

**Paleta de colores:**

| Nombre | Hex |
|---|---|
| Crema (fondo) | `#FBF8EF` |
| Menta | `#EEF5E4` |
| Tinta (texto) | `#1F4A33` |
| Verde hoja (primario) | `#3F7A24` |
| Durazno | `#F8D3C8` |
| Coral (alertas y acentos) | `#B24A40` |
| Bosque | `#2F5D43` |
| Verde claro de apoyo | `#A9CF86` |

En el prototipo también hay lila y celeste pastel para las tarjetas por tipo RIASEC.

**Tipografías:** **Fredoka** (títulos, redondeada) y **Nunito Sans** (texto). Las dos son de Google Fonts.

**Estilo:** pastel, redondeado, amigable, juvenil; nada corporativo.

---

## 8. Datos (Minería de Datos)

| ID | Dataset | Origen | Volumen | Licencia |
|---|---|---|---|---|
| D1 | Holland Code (RIASEC) Test – Open-Source Psychometrics Project (2018) | Internacional, en línea, 2015–2018 | **145 828** tests; 48 ítems Likert y más de 30 variables | Datos anónimos para uso educativo y de investigación |
| D2 | **O*NET 30.3** – Career Interest Types (Dpto. de Trabajo de EE. UU.) | EE. UU. | 8307 filas (~900 ocupaciones), 9 columnas | **CC BY 4.0** |
| D3 | Oferta académica de las IES (instituciones de educación superior) – **SENESCYT** (datosabiertos.gob.ec) | Ecuador | Todas las carreras vigentes; se filtra la provincia de Loja | **CC BY 4.0**, actualización anual |
| D4 | **Instituciones cercanas a Catacocha** (dataset propio) | Sitios oficiales de cada institución | Decenas de filas; crece por provincia | Información pública, con URL y fecha de cada dato |
| D5 | Respuestas de estudiantes en Senda | U. E. Paltas | 20 conversaciones de prueba al inicio | Consentimiento (LOPDP); anonimizado |

**D1:**
- Ítems **R1–R8, I1–I8, A1–A8, S1–S8, E1–E8, C1–C8**: escala 1 (no me gusta) a 5 (me gusta); **0 = sin respuesta**.
- Otras variables: TIPI1–10 (personalidad), **VCL1–VCL16** (lista de palabras: **VCL6, VCL9 y VCL12 son palabras inventadas** que sirven para detectar respuestas al azar), `education` (1 = menos que secundaria … 4 = posgrado), `urban` (1 rural, 2 suburbana, 3 urbana), `gender` (1 masculino, 2 femenino, 3 otro), `age`, `major` (texto) y tiempos (`testelapse`, etc.).
- Variables derivadas: `R, I, A, S, E, C` (promedio de 8 ítems) y `perfil_dominante`.

**D2:** O*NET-SOC Code, Title, Element Name, Scale ID (OI = nivel de interés 1–7; IH = código del interés más alto), Data Value. Se usan las filas con Scale ID = OI y se pivotan a una fila por ocupación con 6 columnas.

**D4, 20 variables (en grupos):**
- **Identificación:** `id_oferta` (clave de la tabla hash), `institucion`, `tipo` (pública / particular cofinanciada / particular / instituto tecnológico), `carrera`, `titulo`.
- **Oferta:** `modalidad` (presencial / a distancia / en línea / híbrida), `duracion_semestres`, `costo_semestre_usd` (0 en públicas), `descuento_paltas`.
- **Ubicación:** `ciudad`, `distancia_km`, `tiempo_bus_min`.
- **Perfil de la carrera:** `R, I, A, S, E, C` (promedio de sus ocupaciones O*NET equivalentes).
- **Trazabilidad:** `fuente_url`, `fecha_consulta`.

**Ejemplos reales del módulo "¿Dónde estudiar?"** (verificados en nov-2026):

| Institución (tipo) | Dónde / viaje | Carrera ejemplo | Costo por semestre | Estimación de la carrera |
|---|---|---|---|---|
| **UTPL, centro Catacocha** (particular) | En Catacocha (Naum Briones y Lauro Guerrero); sin viaje | Carreras tecnológicas UTPL-TEC (2 años, mayoría en línea) | ~USD 300 por periodo de 10 semanas | Consultar |
| UTPL, campus Loja (particular) | Loja ~85 km | Derecho (8 periodos) | USD 1200–1500 referencial (periodo no precisado) | **Confirmar con la UTPL** |
| **UNL** (pública) | Loja ~85 km | Cualquiera de sus 47 carreras (incluye Psicología Clínica) | **USD 0** | USD 0 de colegiatura |
| UIDE Loja (particular) | Loja ~85 km | Marketing (8 sem.) | USD 1624,30 | USD 12 994,40 |
| UIDE Loja | Loja | Ing. en Sistemas de Información (8 sem.) | USD 1773,16 | USD 14 185,28 |
| UIDE Loja | Loja | **Psicología Clínica** (8 sem.) | USD 1851,39 | **USD 14 811,12** |
| IST Juan Montalvo (instituto) | Loja (Sucre 04-35) | Agroecología, Educación Básica, Promoción Social Comunitaria, Gestión Cultural | No publicado; **15 % de descuento para habitantes de Paltas** | Consultar |
| **IST Cariamanga** (público) | Cariamanga, cantón Calvas | Contabilidad, Agroecología, Procesamiento de Alimentos (5 sem.), Mecánica Automotriz | **USD 0** | USD 0 |
| **UTMACH** (pública) | Machala, 155,7 km, 3 h 6 min | Carreras de grado | **USD 0** | USD 0 |

**Limitaciones:**
- D1 no es una muestra ecuatoriana: sirve para aprender patrones y se valida con D5.
- D2 describe ocupaciones de EE. UU.: la equivalencia con carreras se revisa con docentes y orientadores.
- Los costos de D4 cambian cada periodo: cada dato lleva fecha.

**Respuesta para "¿por qué datos de otros países?":** "No existe una base pública ecuatoriana de tests vocacionales de ese tamaño. Aprendemos patrones con datos internacionales y adaptamos y validamos con datos ecuatorianos: SENESCYT, nuestra tabla de Loja y los estudiantes de la U. E. Paltas."

---

## 9. Proceso KDD (Minería de Datos)

1. **Selección.**
   - D1: se conservan los ítems, education, major, age, gender y VCL. Se descartan religión, orientación, voto, estado civil y similares (sensibles y sin aporte). Edades de 16 a 25 para acercarse al público objetivo.
   - D2: Scale ID = OI. D3: provincia de Loja. D5: sin nombres.
2. **Preprocesamiento:**
   - eliminar a quien "conoce" palabras falsas (VCL);
   - más de 4 de 48 ítems vacíos: eliminar; si faltan pocos: imputar con la mediana;
   - eliminar respuestas planas (desviación 0), duplicados y edades imposibles;
   - normalizar los textos de carreras;
   - costos faltantes de D4 → "consultar".
3. **Transformación:**
   - 6 puntajes por persona;
   - `perfil_dominante` y código Holland de 3 letras;
   - normalización min-max a 0–1 (D1 usa escala 1–5 y D2 escala 1–7);
   - pivote de D2;
   - perfil de cada carrera;
   - one-hot de education y gender;
   - texto: minúsculas, palabras vacías, lematización (spaCy en español) y TF-IDF.
4. **Minería:**
   - **K-means** (k elegido con el método del codo);
   - **árbol de decisión y Random Forest** (perfil con respuestas parciales, para que el radar avance desde la sesión 1);
   - **similitud de coseno**;
   - **filtro por reglas** (presupuesto y modalidad);
   - **TF-IDF + Naive Bayes o regresión logística**, con apoyo de un LLM (señales RIASEC y frases de riesgo).
5. **Evaluación** (metas planificadas, **todavía no son resultados**):

| Modelo | Métrica | Meta |
|---|---|---|
| K-means | Silueta | > 0,25 y grupos interpretables |
| Random Forest | F1 macro (validación cruzada de 5 particiones) | > 0,80 |
| Recomendador | Carrera real (`major`) dentro del top 3, en una muestra de D1 | ≥ 40 % |
| Alerta de apoyo | Recall sobre 20 frases de prueba | 100 % |
| Validación local | Encuesta de utilidad, U. E. Paltas | ≥ 70 % la considera útil |

**Herramientas** (gratuitas salvo la API): Python en Google Colab, pandas, NumPy, matplotlib, seaborn, scikit-learn, spaCy, API de Claude (Haiku), Groq y GitHub.

**Escalabilidad:**
- D1, D2 y D3 ya cubren todo; **solo D4 crece**, provincia por provincia, con las mismas 20 variables. Firebase escala solo.
- **Fases:**
  1. U. E. Paltas.
  2. Otros colegios de Catacocha: U. E. Fiscomisional Marista (865 estudiantes) y U. E. Fiscomisional Domingo Celi (846).
  3. Los 16 cantones de Loja.
  4. Todo Ecuador.

---

## 10. Gestión del proyecto
- **Scrum** con sprints de 2 semanas; tablero en GitHub Projects; GitHub Actions; hitos con docentes en las semanas **5, 10 y 16**.

| Sprint | Semanas | Minería de Datos | Producto Senda |
|---|---|---|---|
| 1 | 1–2 | Selección y descarga de D1–D3 | Perfil del proyecto y backlog |
| 2 | 3–4 | EDA y preprocesamiento de D1; levantar D4 | Entrevistas en la U. E. Paltas; pantallas principales |
| 3 | 5–6 | Transformación e integración D1–D4 | **Hito 1:** primera sesión con el tutor |
| 4 | 7–8 | K-means | Sesiones 2 y 3; notificaciones |
| 5 | 9–10 | Random Forest y motor de afinidad con filtro | **Hito 2:** cinco sesiones, radar, modo sin IA |
| 6 | 11–12 | Evaluación y ajuste | Top 3, fichas y "¿Dónde estudiar?" |
| 7 | 13–14 | Minería de texto (D5) y alerta | Alerta y panel del orientador |
| 8 | 15–16 | Validación en la U. E. Paltas e informe | **Entrega final:** demostración |

**Actores (stakeholders) de la U. E. Paltas:**
- **Rectorado:** autoriza el piloto.
- **DECE:** entrevista; revisa las preguntas y las frases de riesgo; recibe las derivaciones.
- **Docentes tutores de 2.º y 3.º:** entrevistas; facilitan las pruebas.
- **Estudiantes:** encuestas, uso, usabilidad y utilidad.
- **Padres y representantes:** firman el consentimiento; opinan sobre los costos.
- **Equipo Senda y docentes de la UIDE.**

---

## 11. Lo que ya está hecho (entregables)
- **Informe técnico** de Minería de Datos (PDF, formato UIDE, 25 páginas), entregado el 24-nov-2026.
- **Diapositivas** (17, animadas). Reparto: María 1–7, Aurora 8–12, Steven 13–17.
  - **María:** 1 Portada, 2 La pregunta, 3 Tres datos (gráficos), 4 Camino desde Catacocha, 5 Solución, 6 Colegio piloto, 7 Cómo trabajamos.
  - **Aurora:** 8 Datos, 9 Tutor, 10 Proceso KDD, 11 Técnicas (tabla comparativa), 12 Metas.
  - **Steven:** 13 Demo de la app (tabla de dónde estudiar), 14 Seis materias, 15 Seguridad, 16 Escalabilidad, 17 Cierre.
- **Guion de exposición** de 20 min, en lenguaje sencillo.
- **Cuaderno de Google Colab** `Senda_EDA_Preprocesamiento.ipynb` (EDA y preprocesamiento de D1). Exporta `dataset_limpio_proyecto.csv` con: ítems R1–C8 limpios, `score_R…score_C`, sus `_z` (StandardScaler), `edad`, `edad_z`, `educacion_ord`, `educacion_ord_z`, `publico_senda` (1 si tiene 16–19 años), dummies `genero_*` y `zona_*`, `tipo_dominante`, `tipo_dominante_cod` y `codigo_holland`.
- **Video promocional** de la app (en curso, hecho con herramientas de IA).

---

## 12. Preguntas frecuentes del docente (respuestas cortas)

| Pregunta | Respuesta |
|---|---|
| ¿Por qué Claude y no Gemini? | Gemini no permite apps para menores de 18; Anthropic sí, con salvaguardas. Usamos Haiku por rápido y barato. |
| ¿Ya tienen resultados? | Todavía no. Son metas planificadas. |
| ¿La app reemplaza al psicólogo? | No. Orienta y, si hace falta, deriva al DECE. |
| ¿Cómo protegen los datos? | El backend anonimiza; Firestore guarda códigos; consentimiento del representante; botón para borrar. |
| ¿De dónde salen los costos? | De las páginas oficiales de cada institución, con fecha; se actualizan cada semestre. |
| ¿Qué es "socrático"? | El tutor no da respuestas: hace preguntas para que el estudiante descubra sus intereses. |

---

## 13. Referencias principales
- Holland, J. L. (1997). *Making vocational choices* (3.ª ed.). PAR.
- Fayyad, U., Piatetsky-Shapiro, G. y Smyth, P. (1996). From data mining to knowledge discovery in databases. *AI Magazine, 17*(3), 37–54.
- Open-Source Psychometrics Project (2018). Answers to the Holland Code (RIASEC) Test. https://openpsychometrics.org/_rawdata/
- National Center for O*NET Development (2026). O*NET 30.3 Database. https://www.onetcenter.org/database.html
- SENESCYT (2025). Oferta académica de las IES. https://datosabiertos.gob.ec/dataset/b2c4bf96-7c3b-40d5-8f8c-3a7a929bdb4b
- Asamblea Nacional del Ecuador (2021). Ley Orgánica de Protección de Datos Personales.
- Asamblea Constituyente (2008). Constitución de la República del Ecuador, art. 356.
- Google (2024). Gemini API Additional Terms of Service.
- Anthropic (2026). Responsible use of Anthropic's models: guidelines for organizations serving minors. https://support.claude.com/en/articles/9307344
- Teleamazonas (2023). Estudio Senescyt: deserción universitaria en Ecuador llega al 20,46 %.
- Cornejo Espinoza (2025). Diario Expreso. · Beltrán (2023). Primicias. · El Diario (2025).
- City Population (2023), censos del INEC. · Escuelas Ecuador (2026). · Rome2Rio (2026).
- UIDE (2026), UNL (2023), UTPL (2026), ISTJM (2026), UTMACH (2025), CES (2026), Senescyt.com.ec (2026).
