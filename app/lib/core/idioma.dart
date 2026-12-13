import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// Acceso corto a los textos traducidos: `context.t.reintentar`.
/// Los textos viven en lib/l10n/app_es.arb (plantilla) y app_en.arb.
extension TextosX on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this);

  /// Código del idioma activo («es» o «en»), para formatos de fecha y número.
  String get idioma => Localizations.localeOf(this).languageCode;
}

/// Idioma elegido dentro de la app. `null` significa «Idioma del teléfono»: la app
/// sigue el idioma del sistema (o el idioma por app de Android 13+).
///
/// Es un ValueNotifier porque lo leen dos lugares lejanos del árbol: el menú de idioma
/// de cada pantalla (que lo cambia) y el MaterialApp de main.dart (que lo aplica con
/// `locale:`). Sin paquetes extra, como el modo de la API simulada.
final idiomaElegido = ValueNotifier<Locale?>(null);

/// Vuelve a pedir los datos a la API cuando cambia el idioma con la pantalla abierta.
///
/// Los textos del ARB cambian solos al cambiar el locale, pero los datos de la API
/// (carreras, mensajes de Brote, ofertas) llegan en el idioma con que se pidieron.
/// Con este mixin, la pantalla los pide otra vez en el idioma nuevo.
mixin RecargarAlCambiarIdioma<T extends StatefulWidget> on State<T> {
  String? _idiomaAnterior;

  /// Lo que hace la pantalla para recargar sus datos (normalmente, su `_cargar()`).
  void alCambiarIdioma();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final actual = Localizations.localeOf(context).languageCode;
    if (_idiomaAnterior != null && _idiomaAnterior != actual) alCambiarIdioma();
    _idiomaAnterior = actual;
  }
}
