import 'package:flutter/material.dart';

/// Tema de SENDA para todo el grupo.
///
/// La semilla es el verde de Senda, el color del cliente (Unidad Educativa Paltas)
/// que usamos desde el prototipo. `temaClaro` y `temaOscuro` salen de la misma
/// función [_construirTema]; solo cambia el brillo.
const colorCliente = Color(0xFF3F7A24);

/// Familias de la fuente del cliente, tal como se declaran en pubspec.yaml (fonts:).
/// Cambiar la tipografía de toda la app es cambiar pubspec.yaml y estas dos líneas.
class Fuentes {
  Fuentes._();

  /// Títulos y botones: Fredoka, redondeada (peso 600).
  static const titulos = 'Fredoka';

  /// Todo el resto del texto: Nunito Sans (pesos 400 a 900).
  static const cuerpo = 'NunitoSans';
}

final temaClaro = _construirTema(Brightness.light);
final temaOscuro = _construirTema(Brightness.dark);

ThemeData _construirTema(Brightness brillo) {
  final claro = brillo == Brightness.light;
  // En claro conservamos los tonos del prototipo (crema, tinta, menta); en oscuro
  // dejamos que fromSeed calcule todos los roles a partir de la misma semilla.
  final esquema = claro
      ? ColorScheme.fromSeed(
          seedColor: colorCliente,
          primary: colorCliente,
          primaryContainer: const Color(0xFFD5EBC2),
          onPrimaryContainer: const Color(0xFF1F4A33),
          secondaryContainer: const Color(0xFFEEF5E4),
          onSecondaryContainer: const Color(0xFF2F5D43),
          surface: const Color(0xFFFBF8EF),
          surfaceContainerLow: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF1F4A33),
          onSurfaceVariant: const Color(0xFF4F6B59),
          outlineVariant: const Color(0xFFDCE7CF),
          error: const Color(0xFFB24A40),
        )
      : ColorScheme.fromSeed(seedColor: colorCliente, brightness: Brightness.dark);

  // Títulos en Fredoka y el resto en Nunito Sans (assets/fonts, licencia OFL).
  // Como cada peso tiene su propio archivo con weight en pubspec.yaml, basta con
  // fontWeight: Flutter elige el archivo de ese peso (ya no hace falta fontVariations).
  final base = ThemeData(brightness: brillo, fontFamily: Fuentes.cuerpo).textTheme.apply(
        fontFamily: Fuentes.cuerpo,
        bodyColor: esquema.onSurface,
        displayColor: esquema.onSurface,
      );
  TextStyle? fredoka(TextStyle? e) =>
      e?.copyWith(fontFamily: Fuentes.titulos, fontWeight: FontWeight.w600);

  return ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: esquema,
    scaffoldBackgroundColor: esquema.surface,
    // La fuente del cliente se aplica aquí, en el constructor del tema, para toda la app.
    fontFamily: Fuentes.cuerpo,
    textTheme: base.copyWith(
      displaySmall: fredoka(base.displaySmall),
      headlineMedium: fredoka(base.headlineMedium),
      headlineSmall: fredoka(base.headlineSmall),
      titleLarge: fredoka(base.titleLarge),
      titleMedium: fredoka(base.titleMedium),
    ),
    extensions: [claro ? SendaAcentos.claro : SendaAcentos.oscuro],
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontFamily: Fuentes.titulos, fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    sliderTheme: SliderThemeData(inactiveTrackColor: esquema.outlineVariant),
  );
}

/// Colores de categoría (tipos RIASEC, integrantes, tipo de institución, avisos).
/// No existen en ColorScheme, así que van en una ThemeExtension con su versión
/// clara y oscura. Cada acento es un par (fondo, texto) con contraste medido (README).
enum Acento { verde, celeste, lila, amarillo, durazno, rosa }

class SendaAcentos extends ThemeExtension<SendaAcentos> {
  const SendaAcentos(this.pares);

  final Map<Acento, (Color, Color)> pares;

  Color fondo(Acento a) => pares[a]!.$1;
  Color texto(Acento a) => pares[a]!.$2;

  static const _claro = <Acento, (Color, Color)>{
    Acento.verde: (Color(0xFFD5EBC2), Color(0xFF2A6E33)),
    Acento.celeste: (Color(0xFFCFE5F5), Color(0xFF1F6A99)),
    Acento.lila: (Color(0xFFE3DBF4), Color(0xFF5A3FA0)),
    Acento.amarillo: (Color(0xFFFBEFC0), Color(0xFF7A5A00)),
    Acento.durazno: (Color(0xFFF8D3C8), Color(0xFF933F24)),
    Acento.rosa: (Color(0xFFF9D0D6), Color(0xFFA8324E)),
  };

  static const claro = SendaAcentos(_claro);

  /// En oscuro se invierte el par: fondo = texto claro oscurecido, texto = fondo pastel.
  static final oscuro = SendaAcentos({
    for (final MapEntry(key: a, value: (f, t)) in _claro.entries) a: (Color.lerp(t, Colors.black, 0.6)!, f),
  });

  @override
  SendaAcentos copyWith({Map<Acento, (Color, Color)>? pares}) => SendaAcentos(pares ?? this.pares);

  @override
  SendaAcentos lerp(SendaAcentos? otro, double t) {
    if (otro == null) return this;
    return SendaAcentos({
      for (final a in Acento.values)
        a: (Color.lerp(fondo(a), otro.fondo(a), t)!, Color.lerp(texto(a), otro.texto(a), t)!),
    });
  }
}

/// Atajos: `context.colores.primary`, `context.acentos.fondo(Acento.lila)`.
extension TemaContexto on BuildContext {
  ColorScheme get colores => Theme.of(this).colorScheme;
  SendaAcentos get acentos => Theme.of(this).extension<SendaAcentos>()!;
}
