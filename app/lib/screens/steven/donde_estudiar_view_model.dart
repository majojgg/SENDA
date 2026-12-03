import 'package:flutter/foundation.dart';

import '../../models/oferta.dart';
import '../../services/servicios.dart';

enum EstadoLista { cargando, error, vacio, datos }

/// Estado y reglas de «¿Dónde estudiar?». La pantalla solo dibuja lo que hay aquí.
/// El servicio llega por el constructor, así las pruebas pasan uno falso.
class DondeEstudiarViewModel extends ChangeNotifier {
  DondeEstudiarViewModel(this.servicio);

  final OfertasService servicio;

  EstadoLista estado = EstadoLista.cargando;
  List<Oferta> ofertas = const [];
  String mensajeError = '';
  FiltroOfertas filtro = const FiltroOfertas();

  bool _activo = true;

  Future<void> cargar() async {
    estado = EstadoLista.cargando;
    notifyListeners();
    try {
      final lista = await servicio.listar(filtro);
      ofertas = lista;
      estado = lista.isEmpty ? EstadoLista.vacio : EstadoLista.datos;
    } on ApiException catch (e) {
      mensajeError = e.mensaje;
      estado = EstadoLista.error;
    }
    // La respuesta puede llegar cuando la pantalla ya se cerró.
    if (_activo) notifyListeners();
  }

  Future<void> cambiarFiltro(FiltroOfertas nuevo) {
    filtro = nuevo;
    return cargar();
  }

  /// Pone en la lista la oferta que volvió del detalle.
  void reemplazar(Oferta actualizada) {
    ofertas = [for (final o in ofertas) o.id == actualizada.id ? actualizada : o];
    notifyListeners();
  }

  @override
  void dispose() {
    _activo = false;
    super.dispose();
  }
}
