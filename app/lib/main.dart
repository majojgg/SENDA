import 'package:flutter/material.dart';

import 'core/idioma.dart';
import 'services/servicios.dart';
import 'tema/tema_app.dart';
import 'screens/inicio_demo_screen.dart';
import 'screens/integrantes.dart';
import 'screens/menu_integrante_screen.dart';

/// Para abrir directamente lo tuyo, sin pasar por la portada:
///   flutter run --dart-define=PANTALLA=maria     menú «María: mis 2 pantallas»
///   flutter run --dart-define=PANTALLA=maria1    solo Mis carreras
///   flutter run --dart-define=PANTALLA=maria2    solo Ficha de carrera
///   (igual con aurora1/aurora2 y steven1/steven2)
/// Sin la variable se abre la portada con los tres integrantes.
const _pantalla = String.fromEnvironment('PANTALLA');

void main() => runApp(const SendaApp());

class SendaApp extends StatelessWidget {
  const SendaApp({super.key});

  Widget _inicio(BuildContext context) {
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
    return MaterialApp(
      onGenerateTitle: (context) => context.t.appTitulo,
      debugShowCheckedModeBanner: false,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: ThemeMode.system,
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
    );
  }
}
