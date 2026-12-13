import 'package:intl/intl.dart';

/// Dólares con los separadores del idioma: «USD 1.851,39» en español y «USD 1,851.39»
/// en inglés (ítem 10). El cero se escribe «USD 0».
String usd(double valor, String idioma) {
  if (valor == 0) return 'USD 0';
  return 'USD ${NumberFormat('#,##0.00', idioma).format(valor)}';
}

/// Montos enteros (rango del bus): «USD 3» → `3`, con el formato del idioma.
String entero(double valor, String idioma) => NumberFormat('#,##0', idioma).format(valor);

/// Minutos a texto: 110 → «1 h 50 min», 45 → «45 min» (igual en español e inglés).
String duracionBus(int minutos) {
  final h = minutos ~/ 60;
  final m = minutos % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m min';
}

/// Kilómetros sin decimales inútiles: 85.0 → «85 km», 155.7 → «155,7 km» (es) o «155.7 km» (en).
String kilometros(double km, String idioma) => '${NumberFormat('#,##0.#', idioma).format(km)} km';

/// Fecha de consulta «2026-11» → «noviembre de 2026» (es) o «November 2026» (en).
String mesConsulta(String aaaaMm, String idioma) {
  final partes = aaaaMm.split('-');
  final anio = int.tryParse(partes.first);
  final mes = partes.length > 1 ? int.tryParse(partes[1]) : null;
  if (anio == null || mes == null) return aaaaMm;
  return DateFormat.yMMMM(idioma).format(DateTime(anio, mes));
}
