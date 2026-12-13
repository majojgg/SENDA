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
