import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:senda/core/idioma.dart';
import 'package:senda/core/formato.dart';
import 'package:senda/models/oferta.dart';
import 'package:senda/screens/aurora/mini_retos_screen.dart';
import 'package:senda/screens/integrantes.dart';
import 'package:senda/screens/maria/ficha_carrera_screen.dart';
import 'package:senda/screens/steven/detalle_oferta_screen.dart';
import 'package:senda/screens/steven/donde_estudiar_screen.dart';
import 'package:senda/screens/maria/mis_carreras_screen.dart';
import 'package:senda/screens/aurora/sesion_tutor_screen.dart';
import 'package:senda/services/api_simulada.dart';
import 'package:senda/services/servicios.dart';
import 'package:senda/tema/tema_app.dart';

/// Lee los JSON de assets/api directamente del disco (sin E/S asíncrona del bundle de Flutter).
class _BundleDeDisco extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));

  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

ApiSimulada _api() => ApiSimulada(
      retardo: Duration.zero,
      retardoLento: Duration.zero,
      bundle: _BundleDeDisco(),
    );

/// Carga las fuentes reales de la app; con la fuente de prueba (Ahem) los textos miden de más.
Future<void> _cargarFuentes() async {
  for (final familia in ['Fredoka', 'NunitoSans']) {
    // Un archivo estático por peso (assets/fonts/Familia-Peso.ttf), como en pubspec.yaml.
    final cargador = FontLoader(familia);
    final archivos = Directory('assets/fonts').listSync().whereType<File>().where(
          (f) => f.uri.pathSegments.last.startsWith('$familia-') && f.path.endsWith('.ttf'),
        );
    for (final archivo in archivos) {
      cargador.addFont(Future.value(ByteData.sublistView(Uint8List.fromList(archivo.readAsBytesSync()))));
    }
    await cargador.load();
  }
}

/// App de prueba con los delegados de idioma (español por defecto, como la app real).
Widget _app(Widget pantalla, {Locale idioma = const Locale('es')}) => MaterialApp(
      theme: temaClaro,
      locale: idioma,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        ClienteApi.idioma = context.idioma;
        return child!;
      },
      home: pantalla,
    );

/// Pantalla alta para que la lista construya todas las tarjetas (ListView es perezoso).
void _pantallaAlta(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_cargarFuentes);

  group('Formato', () {
    test('dólares, km y bus', () {
      expect(usd(1851.39, 'es'), 'USD 1.851,39');
      expect(usd(14811.12, 'es'), 'USD 14.811,12');
      expect(usd(0, 'es'), 'USD 0');
      expect(kilometros(155.7, 'es'), '155,7 km');
      expect(kilometros(85, 'es'), '85 km');
      expect(duracionBus(110), '1 h 50 min');
    });

    test('montos, km y fechas en inglés (ítem 10)', () async {
      await initializeDateFormatting('es');
      await initializeDateFormatting('en');
      expect(usd(1851.39, 'en'), 'USD 1,851.39');
      expect(kilometros(155.7, 'en'), '155.7 km');
      expect(mesConsulta('2026-11', 'es'), 'noviembre de 2026');
      expect(mesConsulta('2026-11', 'en'), 'November 2026');
    });

    test('plurales del ARB (ítem 10)', () async {
      final es = await AppLocalizations.delegate.load(const Locale('es'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(es.semestres(1), '1 semestre');
      expect(es.semestres(10), '10 semestres');
      expect(en.semestres(1), '1 semester');
      expect(en.semestres(10), '10 semesters');
      expect(es.nOpciones(1), '1 opción');
      expect(en.nOpciones(15), '15 options');
    });

    test('costo estimado = costo × semestres', () {
      final api = _api();
      final cliente = ClienteApi(cliente: api.cliente);
      return OfertasService(cliente).listar(const FiltroOfertas(carrera: 'Psicología Clínica')).then((lista) {
        final uide = lista.firstWhere((o) => o.institucion.startsWith('UIDE'));
        expect(uide.costoEstimado, closeTo(14811.12, 0.001));
        final unl = lista.firstWhere((o) => o.institucion.contains('UNL'));
        expect(unl.costoEstimado, 0);
      });
    });
  });

  group('Mis carreras (María)', () {
    testWidgets('con datos muestra top 3 y radar', (tester) async {
      _pantallaAlta(tester);
      await tester.pumpWidget(_app(MisCarrerasScreen(api: _api(), servicio: PerfilService(ClienteApi(cliente: _api().cliente)))));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Arquitectura'), findsOneWidget);
      expect(find.text('89%'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
    });

    testWidgets('error muestra Reintentar y se recupera', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.error;
      await tester.pumpWidget(_app(MisCarrerasScreen(api: api, servicio: PerfilService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      api.modo.value = ModoApi.normal;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Arquitectura'), findsOneWidget);
    });

    testWidgets('vacío pide completar la primera sesión', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.vacio;
      await tester.pumpWidget(_app(MisCarrerasScreen(api: api, servicio: PerfilService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Completa tu primera sesión'), findsOneWidget);
    });
  });

  group('Sesión con el tutor (Aurora)', () {
    testWidgets('con datos: historial y respuesta del tutor', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(SesionTutorScreen(api: api, servicio: ChatService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.textContaining('Imagina un día normal'), findsOneWidget);
      await tester.tap(find.text('Ayudar a otros'));
      await tester.pumpAndSettle();
      expect(find.textContaining('oficina, en el campo'), findsOneWidget);
    });

    testWidgets('error: burbuja con Reintentar que conserva el mensaje', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(SesionTutorScreen(api: api, servicio: ChatService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      api.modo.value = ModoApi.error;
      await tester.tap(find.text('Ayudar a otros'));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('Ayudar a otros'), findsOneWidget);
      api.modo.value = ModoApi.normal;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsNothing);
      expect(find.textContaining('oficina, en el campo'), findsOneWidget);
    });

    testWidgets('vacío: saludo inicial', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.vacio;
      await tester.pumpWidget(_app(SesionTutorScreen(api: api, servicio: ChatService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.textContaining('Soy Brote'), findsOneWidget);
      expect(find.text('¡Estoy listo!'), findsOneWidget);
    });
  });

  group('¿Dónde estudiar? (Steven)', () {
    testWidgets('con datos: 15 ofertas ordenadas, UTPL Catacocha primero', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(DondeEstudiarScreen(api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('15 opciones'), findsOneWidget);
      expect(find.text('UTPL · Centro Catacocha'), findsOneWidget);
    });

    testWidgets('error: Sin conexión', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.error;
      await tester.pumpWidget(_app(DondeEstudiarScreen(api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('vacío: sin ofertas con ese presupuesto', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.vacio;
      await tester.pumpWidget(_app(DondeEstudiarScreen(api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('No hay ofertas con ese presupuesto'), findsOneWidget);
    });
  });

  group('Ficha de carrera (María, pantalla 2)', () {
    testWidgets('con datos: afinidad, perfil ideal y qué se estudia', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(FichaCarreraScreen(api: api, servicio: FichaService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Arquitectura'), findsOneWidget);
      expect(find.text('89%'), findsOneWidget);
      expect(find.text('A·I·S'), findsOneWidget);
      expect(find.text('Historia de la arquitectura'), findsOneWidget);
    });

    testWidgets('error: Reintentar', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.error;
      await tester.pumpWidget(_app(FichaCarreraScreen(api: api, servicio: FichaService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('vacío: ficha no disponible (404)', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(FichaCarreraScreen(
        idCarrera: 'ing_ambiental',
        api: api,
        servicio: FichaService(ClienteApi(cliente: api.cliente)),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Esta ficha todavía no está disponible'), findsOneWidget);
    });
  });

  group('Mini retos (Aurora, pantalla 2)', () {
    testWidgets('con datos: responde los 4 retos y ve el resultado', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(MiniRetosScreen(api: api, servicio: RetosService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('RETO 1 DE 4'), findsOneWidget);
      await tester.tap(find.text('Armar o reparar algo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buscar datos y comprobar que todo tenga sentido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Construir las bancas y los juegos con mis manos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Armo una tabla y reviso cada dato'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Hoy elegiste más como'), findsOneWidget);
      expect(find.text('Repetir los retos'), findsOneWidget);
    });

    testWidgets('error: Reintentar', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.error;
      await tester.pumpWidget(_app(MiniRetosScreen(api: api, servicio: RetosService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('vacío: hoy no hay retos', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.vacio;
      await tester.pumpWidget(_app(MiniRetosScreen(api: api, servicio: RetosService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Hoy no hay retos nuevos'), findsOneWidget);
    });
  });

  group('Detalle de institución (Steven, pantalla 2)', () {
    testWidgets('con datos: costo total y bus', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(DetalleOfertaScreen(oferta: ofertaEjemplo, api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('UIDE · Loja'), findsOneWidget);
      expect(find.text('USD 14.811,12'), findsOneWidget);
      expect(find.text('USD 3 a 11 por trayecto'), findsOneWidget);
    });

    testWidgets('error: Sin conexión', (tester) async {
      _pantallaAlta(tester);
      final api = _api()..modo.value = ModoApi.error;
      await tester.pumpWidget(_app(DetalleOfertaScreen(oferta: ofertaEjemplo, api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('vacío: oferta no disponible (404)', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(DetalleOfertaScreen(
        oferta: Oferta.fromJson({
          'id_oferta': 'OF-999',
          'institucion': 'X',
          'tipo': 'publica',
          'carrera': 'X',
          'ciudad': 'Loja',
          'fuente': 'X',
          'fecha_consulta': '2026-11',
        }),
        api: api,
        servicio: OfertasService(ClienteApi(cliente: api.cliente)),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Esta oferta ya no está disponible'), findsOneWidget);
    });
  });

  group('Navegación lista → detalle (Steven, GPE S4)', () {
    testWidgets('doble toque abre un solo detalle; guardar vuelve a la lista con SnackBar', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(DondeEstudiarScreen(api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();

      await tester.tap(find.text('UIDE · Loja').first);
      await tester.tap(find.text('UIDE · Loja').first, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(DetalleOfertaScreen), findsOneWidget);

      await tester.tap(find.text('Guardar en mis opciones'));
      await tester.pump();
      expect(find.text('Guardando…'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('En mis opciones · quitar'), findsOneWidget);
      expect(find.text('UIDE · Loja quedó en tus opciones'), findsOneWidget);

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.byType(DetalleOfertaScreen), findsNothing);
      expect(find.text('UIDE · Loja quedó en tus opciones'), findsOneWidget);
      expect(find.text('En mis opciones'), findsOneWidget);
    });

    testWidgets('volver sin cambios no muestra SnackBar', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(DondeEstudiarScreen(api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UIDE · Loja').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('Inglés (ítems 9 y 11)', () {
    tearDown(() => ClienteApi.idioma = 'es');

    testWidgets('Mis carreras en inglés, con datos de la API en inglés', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(MisCarrerasScreen(api: api, servicio: PerfilService(ClienteApi(cliente: api.cliente))),
          idioma: const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('Careers that suit you'), findsOneWidget);
      expect(find.text('Your top 3'), findsOneWidget);
      expect(find.text('Architecture'), findsOneWidget);
      expect(find.text('10 semesters'), findsWidgets);
      expect(find.text('Tu top 3'), findsNothing);
    });

    testWidgets('Detalle en inglés: montos y fecha con formato del idioma', (tester) async {
      _pantallaAlta(tester);
      final api = _api();
      await tester.pumpWidget(_app(
          DetalleOfertaScreen(oferta: ofertaEjemplo, api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente))),
          idioma: const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('USD 14,811.12'), findsOneWidget);
      expect(find.text('USD 3 to 11 per trip'), findsOneWidget);
      expect(find.textContaining('November 2026'), findsOneWidget);
      expect(find.text('Save to my options'), findsOneWidget);
    });

    testWidgets('Los textos de Material también cambian de idioma', (tester) async {
      await tester.pumpWidget(_app(const SizedBox(), idioma: const Locale('en')));
      final ctx = tester.element(find.byType(SizedBox));
      expect(MaterialLocalizations.of(ctx).okButtonLabel, 'OK');
      expect(MaterialLocalizations.of(ctx).backButtonTooltip, 'Back');
      await tester.pumpWidget(_app(const SizedBox(), idioma: const Locale('es')));
      final ctxEs = tester.element(find.byType(SizedBox));
      expect(MaterialLocalizations.of(ctxEs).cancelButtonLabel, 'Cancelar');
    });
  });
}
