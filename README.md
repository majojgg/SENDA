# SENDA

Orientación vocacional con inteligencia artificial y minería de datos para jóvenes de Catacocha (Loja).
Proyecto integrador del quinto nivel · UIDE Sede Loja · Cliente piloto: Unidad Educativa Paltas.

**Equipo:** María Guanca · Aurora Zhuma · Steven Chininin

## Carpetas

| Carpeta | Contenido |
|---|---|
| `app/` | App Flutter (Android). Fase I: tres pantallas con API simulada |
| `backend/` | Cloud Functions en Python, reglas de Firestore y prompts del tutor (Fase II) |
| `modelo/` | Cuaderno de Colab (KDD), modelos `.pkl` y perfiles de carreras en JSON |
| `docs/` | Informe de la Fase I, figuras, capturas y generador del informe |

## Fase I: las tres pantallas

| Integrante | Pantalla | Archivo | API simulada |
|---|---|---|---|
| María Guanca | Mis carreras (radar RIASEC + top 3) | `app/lib/screens/mis_carreras_screen.dart` | `GET /perfil/{codigo}` |
| Aurora Zhuma | Sesión con el tutor (chat con Brote) | `app/lib/screens/sesion_tutor_screen.dart` | `GET /chat/historial`, `POST /chat` |
| Steven Chininin | ¿Dónde estudiar? | `app/lib/screens/donde_estudiar_screen.dart` | `GET /ofertas?carrera=&presupuesto=&tipo=&modalidad=` |

Cada pantalla muestra los estados **carga, error, vacío y con datos**. En la esquina superior derecha de cada
una hay un ícono de frasco (modo de demostración) para cambiar el modo de la API simulada y verlos en el teléfono.

Las pantallas llaman con `package:http` a rutas REST; un `MockClient` (`app/lib/services/api_simulada.dart`)
responde con los JSON de `app/assets/api/`. Cuando exista el backend solo se cambia el cliente y la URL base.
Los datos de María y Aurora son de ejemplo del prototipo; los de Steven salen del dataset D4 (nov-2026) y los
campos `null` se muestran como «consultar».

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
flutter run              # abre la portada con las tres pantallas
```

Para abrir directamente una sola pantalla:

```bash
flutter run --dart-define=PANTALLA=maria     # Mis carreras
flutter run --dart-define=PANTALLA=aurora    # Sesión con el tutor
flutter run --dart-define=PANTALLA=steven    # ¿Dónde estudiar?
```

## Pruebas

```bash
cd app
flutter analyze
flutter test
```

## Capturas y videos de la Fase I

Guarda las capturas del teléfono en `docs/capturas/` con este nombre:
`maria_carga.png`, `maria_error.png`, `maria_vacio.png`, `maria_datos.png` (igual para `aurora_` y `steven_`).
Luego regenera el informe con `python docs/informe/generar_informe.py` (necesita `python-docx`).

## Reglas del proyecto

Senda orienta, no diagnostica y no decide. En desarrollo solo se usan datos ficticios; a la IA solo llega texto
anónimo. Más contexto en `CLAUDE.md`.
