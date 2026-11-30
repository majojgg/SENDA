/// Una oferta académica del dataset D4 (instituciones cercanas a Catacocha).
class Oferta {
  const Oferta({
    required this.id,
    required this.institucion,
    required this.tipo,
    required this.carrera,
    required this.modalidad,
    required this.duracionSemestres,
    required this.costoSemestre,
    required this.ciudad,
    required this.distanciaKm,
    required this.tiempoBusMin,
    required this.busCostoMin,
    required this.busCostoMax,
    required this.descuentoPaltas,
    required this.nota,
    required this.fuente,
    required this.fechaConsulta,
    this.guardada = false,
  });

  final String id;
  final String institucion;

  /// `publica`, `particular` o `instituto`.
  final String tipo;
  final String carrera;
  final String? modalidad;
  final int? duracionSemestres;

  /// Nulo cuando la institución no publica el costo: la app muestra «consultar».
  final double? costoSemestre;
  final String ciudad;
  final double? distanciaKm;
  final int? tiempoBusMin;

  /// Costo del bus por trayecto desde Catacocha (rango en USD). Nulo si no se conoce.
  final double? busCostoMin;
  final double? busCostoMax;
  final int? descuentoPaltas;
  final String? nota;
  final String fuente;
  final String fechaConsulta;

  /// El estudiante la guardó como una de sus opciones (POST /ofertas/{id}/guardada).
  final bool guardada;

  Oferta copiar({required bool guardada}) => Oferta(
        id: id,
        institucion: institucion,
        tipo: tipo,
        carrera: carrera,
        modalidad: modalidad,
        duracionSemestres: duracionSemestres,
        costoSemestre: costoSemestre,
        ciudad: ciudad,
        distanciaKm: distanciaKm,
        tiempoBusMin: tiempoBusMin,
        busCostoMin: busCostoMin,
        busCostoMax: busCostoMax,
        descuentoPaltas: descuentoPaltas,
        nota: nota,
        fuente: fuente,
        fechaConsulta: fechaConsulta,
        guardada: guardada,
      );

  /// Costo estimado de la carrera = costo por semestre × semestres.
  /// Solo colegiatura: no incluye transporte, vivienda ni materiales.
  double? get costoEstimado {
    final costo = costoSemestre;
    if (costo == null) return null;
    if (costo == 0) return 0;
    final semestres = duracionSemestres;
    return semestres == null ? null : costo * semestres;
  }

  factory Oferta.fromJson(Map<String, dynamic> json) => Oferta(
        id: json['id_oferta'] as String,
        institucion: json['institucion'] as String,
        tipo: json['tipo'] as String,
        carrera: json['carrera'] as String,
        modalidad: json['modalidad'] as String?,
        duracionSemestres: json['duracion_semestres'] as int?,
        costoSemestre: (json['costo_semestre_usd'] as num?)?.toDouble(),
        ciudad: json['ciudad'] as String,
        distanciaKm: (json['distancia_km'] as num?)?.toDouble(),
        tiempoBusMin: json['tiempo_bus_min'] as int?,
        busCostoMin: (json['bus_costo_usd_min'] as num?)?.toDouble(),
        busCostoMax: (json['bus_costo_usd_max'] as num?)?.toDouble(),
        descuentoPaltas: json['descuento_paltas'] as int?,
        nota: json['nota'] as String?,
        fuente: json['fuente'] as String,
        fechaConsulta: json['fecha_consulta'] as String,
        guardada: json['guardada'] as bool? ?? false,
      );
}

/// Parámetros de GET /ofertas?carrera=…&presupuesto=…&tipo=…&modalidad=…
class FiltroOfertas {
  const FiltroOfertas({
    this.carrera,
    this.presupuesto,
    this.tipo,
    this.modalidad,
  });

  final String? carrera;

  /// Presupuesto máximo por semestre en USD (nulo = sin límite).
  final double? presupuesto;
  final String? tipo;
  final String? modalidad;

  Map<String, String> toQuery() => {
        'carrera': ?carrera,
        if (presupuesto != null) 'presupuesto': presupuesto!.toStringAsFixed(0),
        'tipo': ?tipo,
        'modalidad': ?modalidad,
      };

  FiltroOfertas copiar({
    Object? carrera = _igual,
    Object? presupuesto = _igual,
    Object? tipo = _igual,
    Object? modalidad = _igual,
  }) =>
      FiltroOfertas(
        carrera: identical(carrera, _igual) ? this.carrera : carrera as String?,
        presupuesto: identical(presupuesto, _igual) ? this.presupuesto : presupuesto as double?,
        tipo: identical(tipo, _igual) ? this.tipo : tipo as String?,
        modalidad: identical(modalidad, _igual) ? this.modalidad : modalidad as String?,
      );

  static const Object _igual = Object();
}
