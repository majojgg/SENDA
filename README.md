# SENDA

Orientación vocacional con inteligencia artificial y minería de datos para jóvenes de Catacocha (Loja).
Proyecto integrador del quinto nivel · UIDE Sede Loja · Cliente piloto: Unidad Educativa Paltas.

**Equipo:** María Guanca · Aurora Zhuma · Steven Chininin

## Carpetas

| Carpeta | Contenido |
|---|---|
| `app/` | App Flutter (Android). Fase I: dos pantallas por integrante con API simulada |
| `backend/` | Cloud Functions en Python, reglas de Firestore y prompts del tutor (Fase II) |
| `modelo/` | Cuaderno de Colab (KDD), modelos `.pkl` y perfiles de carreras en JSON |
| `docs/` | Informe de la Fase I, figuras, capturas y generador del informe |

## Fase I: dos pantallas por integrante

Cada integrante tiene **su carpeta** en `app/lib/screens/` con sus 2 pantallas y una guía `LEEME.md`
(cómo correrlas en su teléfono y su computadora, cómo mostrar los 4 estados, qué capturas y video entregar).

| Integrante | Carpeta y guía | Pantalla 1 | Pantalla 2 |
|---|---|---|---|
| María Guanca | [`maria/`](app/lib/screens/maria/LEEME.md) | Mis carreras (radar + top 3) | Ficha de carrera |
| Aurora Zhuma | [`aurora/`](app/lib/screens/aurora/LEEME.md) | Sesión con el tutor (chat) | Mini retos de profesiones |
| Steven Chininin | [`steven/`](app/lib/screens/steven/LEEME.md) | ¿Dónde estudiar? | Detalle de institución |

Cada pantalla muestra los estados **carga, error, vacío y con datos**. En la esquina superior derecha hay un ícono
de frasco (modo de demostración) para cambiar el modo de la API simulada y verlos en el teléfono.

Las pantallas llaman con `package:http` a rutas REST; un `MockClient` (`app/lib/services/api_simulada.dart`)
responde con los JSON de `app/assets/api/`. Cuando exista el backend solo se cambia el cliente y la URL base.
Los datos de María y Aurora son de ejemplo del prototipo; los de Steven salen del dataset D4 (nov-2026) y los
campos `null` se muestran como «consultar».

Vista previa de cómo se ve cada pantalla (4 estados): [`docs/vista_previa/`](docs/vista_previa)
(`hoja_maria.png`, `hoja_aurora.png`, `hoja_steven.png`). Son imágenes hechas en la computadora, no las capturas del teléfono.

## Cómo correrlo en un teléfono Android

1. Instala Flutter (3.x) y Android Studio (o solo las herramientas de línea de comandos de Android).
2. En el teléfono: Ajustes → Acerca del teléfono → toca 7 veces «Número de compilación» →
   Opciones de desarrollador → activa **Depuración USB**.
3. Conecta el teléfono por cable USB y acepta el aviso «¿Permitir depuración USB?».
4. En una terminal:

```bash
git clone https://github.com/majojgg/SENDA.git
cd SENDA/app
flutter pub get
flutter devices          # el teléfono debe aparecer en la lista
flutter run              # abre la portada con los tres integrantes
```

Para ir directo a lo tuyo:

```bash
flutter run --dart-define=PANTALLA=maria     # menú «María: mis 2 pantallas» (igual con aurora y steven)
flutter run --dart-define=PANTALLA=maria1    # solo la pantalla 1 de María (maria2, aurora1, aurora2, steven1, steven2)
```

## Pruebas

```bash
cd app
flutter analyze
flutter test
```

## Capturas y videos de la Fase I

Guarda las capturas del teléfono en `docs/capturas/` con este nombre: `maria_1_carga.png`, `maria_1_error.png`,
`maria_1_vacio.png`, `maria_1_datos.png` y lo mismo con `maria_2_…` (igual para `aurora_` y `steven_`).
Luego regenera el informe con `python docs/informe/generar_informe.py` (necesita `python-docx`).

## Reglas del proyecto

Senda orienta, no diagnostica y no decide. En desarrollo solo se usan datos ficticios; a la IA solo llega texto
anónimo. Más contexto en `CLAUDE.md`.
