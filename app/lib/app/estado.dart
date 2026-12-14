import 'package:flutter/material.dart';

import '../services/api_simulada.dart';
import '../services/servicios.dart';
import 'datos/almacen.dart';
import 'datos/catalogo.dart';
import 'datos/motor.dart';

/// Lo que comparten las pantallas de la app real.
class EstadoSenda {
  EstadoSenda({required this.catalogo, required this.datos, AssetBundle? bundle})
    : motor = Motor(catalogo, datos),
      // Las pantallas de ofertas leen el dataset D4 sin retardos ni modos de demostración,
      // y las opciones guardadas quedan en el teléfono.
      api = ApiSimulada(
        retardo: Duration.zero,
        demo: false,
        bundle: bundle,
        guardadas: datos.ofertasGuardadas,
        alGuardar: datos.guardar,
      );

  final Catalogo catalogo;
  final Almacen datos;
  final Motor motor;
  final ApiSimulada api;

  late final OfertasService ofertas = OfertasService(ClienteApi(cliente: api.cliente));

  /// Pestaña visible de la pantalla principal: 0 Senda, 2 Perfil, 3 Carreras.
  final pestana = ValueNotifier<int>(0);
}

/// Entrega [EstadoSenda] al árbol y reconstruye cuando cambian los datos del estudiante.
class Senda extends InheritedNotifier<Almacen> {
  Senda({super.key, required this.estado, required super.child}) : super(notifier: estado.datos);

  final EstadoSenda estado;

  static EstadoSenda de(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Senda>()!.estado;
}
