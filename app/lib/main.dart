import 'package:flutter/material.dart';

import 'app/app_real.dart';
import 'app/datos/almacen.dart';
import 'app/datos/catalogo.dart';
import 'app/estado.dart';
import 'core/idioma.dart';
import 'services/servicios.dart';
import 'tema/tema_app.dart';
import 'screens/inicio_demo_screen.dart';
import 'screens/integrantes.dart';
import 'screens/menu_integrante_screen.dart';
import 'screens/muestra_tipografica_screen.dart';

/// Sin variables se abre la app de Senda (bienvenida, cuenta, sesiones y carreras).
/// Las pantallas de la Fase I, con la API simulada, siguen disponibles para las defensas:
///   flutter run --dart-define=PANTALLA=demo      portada con los tres integrantes
///   flutter run --dart-define=PANTALLA=maria     menú «María: mis 2 pantallas»
///   flutter run --dart-define=PANTALLA=maria1    solo Mis carreras
///   flutter run --dart-define=PANTALLA=maria2    solo Ficha de carrera
///   (igual con aurora1/aurora2 y steven1/steven2)
///   flutter run --dart-define=PANTALLA=tipografia  muestra tipográfica (GPE S7)
const _pantalla = String.fromEnvironment('PANTALLA');

Future<void> main() async {
  if (_pantalla.isNotEmpty) return runApp(const SendaApp());

  WidgetsFlutterBinding.ensureInitialized();
  final datos = await Almacen.abrir();
  final catalogo = await Catalogo.cargar();
  if (datos.idioma != null) idiomaElegido.value = Locale(datos.idioma!);
  idiomaElegido.addListener(() {
    datos.idioma = idiomaElegido.value?.languageCode;
    datos.guardar();
  });
  runApp(AppReal(estado: EstadoSenda(catalogo: catalogo, datos: datos)));
}

class SendaApp extends StatelessWidget {
  const SendaApp({super.key});

  Widget _inicio(BuildContext context) {
    if (_pantalla == 'tipografia') return const MuestraTipograficaScreen();
    for (final integrante in integrantes) {
      if (_pantalla == integrante.clave) return MenuIntegranteScreen(integrante: integrante);
      for (var i = 0; i < integrante.pantallas.length; i++) {
        if (_pantalla == '${integrante.clave}${i + 1}') return integrante.pantallas[i].construir(context);
      }
    }
    return const InicioDemoScreen();
  }

  @override
  Widget build(BuildContext context) {
    // El menú de idioma cambia idiomaElegido; aquí se aplica con `locale:`.
    // null = idioma del teléfono (Flutter usa el del sistema o el idioma por app).
    return ValueListenableBuilder<Locale?>(
      valueListenable: idiomaElegido,
      builder: (context, idioma, _) => MaterialApp(
        onGenerateTitle: (context) => context.t.appTitulo,
        debugShowCheckedModeBanner: false,
        theme: temaClaro,
        darkTheme: temaOscuro,
        themeMode: ThemeMode.system,
        locale: idioma,
        // Delegados de la app, de Material, de Cupertino y de Widgets (vienen en la lista generada).
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        // [es, en]: el español va primero y es el idioma por defecto (l10n.yaml).
        supportedLocales: AppLocalizations.supportedLocales,
        // El idioma activo también viaja a la API (cabecera Accept-Language).
        builder: (context, child) {
          ClienteApi.idioma = context.idioma;
          return child!;
        },
        home: Builder(builder: _inicio),
      ),
    );
  }
}
