/// Dólares al estilo ecuatoriano: «USD 1.851,39». El cero se escribe «USD 0».
String usd(double valor) {
  if (valor == 0) return 'USD 0';
  final partes = valor.toStringAsFixed(2).split('.');
  final entero = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'USD $entero,${partes[1]}';
}

/// Minutos a texto: 110 → «1 h 50 min», 45 → «45 min».
String duracionBus(int minutos) {
  final h = minutos ~/ 60;
  final m = minutos % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m min';
}

/// Kilómetros sin decimales inútiles: 85.0 → «85 km», 155.7 → «155,7 km».
String kilometros(double km) {
  final texto = km == km.roundToDouble() ? km.toInt().toString() : km.toStringAsFixed(1).replaceAll('.', ',');
  return '$texto km';
}
