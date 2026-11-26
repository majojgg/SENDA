import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/core/formato.dart';
import 'package:senda/models/oferta.dart';
import 'package:senda/screens/donde_estudiar_screen.dart';
import 'package:senda/screens/mis_carreras_screen.dart';
import 'package:senda/screens/sesion_tutor_screen.dart';
import 'package:senda/services/api_simulada.dart';
import 'package:senda/services/servicios.dart';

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
  for (final (familia, ruta) in [
    ('Fredoka', 'assets/fonts/Fredoka.ttf'),
    ('NunitoSans', 'assets/fonts/NunitoSans.ttf'),
  ]) {
    final cargador = FontLoader(familia)
      ..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(File(ruta).readAsBytesSync()))));
    await cargador.load();
  }
}

Widget _app(Widget pantalla) => MaterialApp(home: pantalla);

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
      expect(usd(1851.39), 'USD 1.851,39');
      expect(usd(14811.12), 'USD 14.811,12');
      expect(usd(0), 'USD 0');
      expect(kilometros(155.7), '155,7 km');
      expect(kilometros(85), '85 km');
      expect(duracionBus(110), '1 h 50 min');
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
}
