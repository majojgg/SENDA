import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../services/servicios.dart';
import '../tema/tema_app.dart';
import 'estado.dart';
import 'pantallas/bienvenida.dart';
import 'pantallas/principal.dart';

/// La app de Senda: bienvenida y cuenta, y después las pestañas.
class AppReal extends StatelessWidget {
  const AppReal({super.key, required this.estado});

  final EstadoSenda estado;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: idiomaElegido,
      builder: (context, idioma, _) => MaterialApp(
        onGenerateTitle: (context) => context.t.appTitulo,
        debugShowCheckedModeBanner: false,
        theme: temaClaro,
        darkTheme: temaOscuro,
        themeMode: ThemeMode.system,
        locale: idioma,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Senda va encima del Navigator: las rutas que se abren también ven el estado.
        builder: (context, child) {
          ClienteApi.idioma = context.idioma;
          return Senda(estado: estado, child: child!);
        },
        home: const _Raiz(),
      ),
    );
  }
}

class _Raiz extends StatelessWidget {
  const _Raiz();

  @override
  Widget build(BuildContext context) => Senda.de(context).datos.dentro ? const Principal() : const Bienvenida();
}
