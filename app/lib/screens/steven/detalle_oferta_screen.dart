import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../models/oferta.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import '../../widgets/detalle_oferta.dart';
import '../../tema/tema_app.dart';

enum _Estado { cargando, error, vacio, datos }

/// Pantalla 2 de Steven Chininin: «Detalle de institución».
/// Recibe la oferta tocada en «¿Dónde estudiar?», la refresca con GET /ofertas/{id}
/// (costo, distancia, bus, fuente) y deja guardarla con POST /ofertas/{id}/guardada.
/// Al volver (flecha o gesto) devuelve la oferta actualizada con Navigator.pop.
class DetalleOfertaScreen extends StatefulWidget {
  const DetalleOfertaScreen({super.key, required this.oferta, this.servicio, this.api});

  final Oferta oferta;
  final OfertasService? servicio;
  final ApiSimulada? api;

  @override
  State<DetalleOfertaScreen> createState() => _DetalleOfertaScreenState();
}

class _DetalleOfertaScreenState extends State<DetalleOfertaScreen> {
  late final OfertasService _servicio = widget.servicio ?? OfertasService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Estado _estado = _Estado.cargando;
  late Oferta _oferta = widget.oferta;
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _estado = _Estado.cargando);
    try {
      final oferta = await _servicio.detalle(widget.oferta.id);
      if (!mounted) return;
      setState(() {
        _oferta = oferta;
        _estado = _Estado.datos;
      });
    } on RecursoNoEncontrado {
      if (!mounted) return;
      setState(() => _estado = _Estado.vacio);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensaje;
        _estado = _Estado.error;
      });
    }
  }

  /// Llama a la API; el botón se deshabilita mientras tanto (ver BotonGuardar).
  Future<void> _alternarGuardada() async {
    try {
      final oferta = await _servicio.guardar(_oferta.id, !_oferta.guardada);
      if (!mounted) return;
      setState(() => _oferta = oferta);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              oferta.guardada
                  ? '${oferta.institucion} quedó en tus opciones'
                  : '${oferta.institucion} salió de tus opciones',
            ),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo guardar: ${e.mensaje}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sin cambios se vuelve normal (la lista recibe null). Con cambios se intercepta
    // el retroceso para devolver la oferta actualizada.
    return PopScope<Oferta>(
      canPop: _oferta.guardada == widget.oferta.guardada,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_oferta);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 0),
                child: EncabezadoPantalla(
                  titulo: 'Detalle de institución',
                  subtitulo: 'Pantalla 2 de Steven · costo total y bus',
                  accion: MenuModoDemo(api: _api, alCambiar: _cargar),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: switch (_estado) {
                  _Estado.cargando => const EsqueletoDetalle(),
                  _Estado.error => EstadoMensaje(
                    icono: Icons.wifi_off_rounded,
                    titulo: _mensajeError,
                    detalle: 'No pudimos traer el detalle. Revisa tu internet y vuelve a intentarlo.',
                    etiquetaBoton: 'Reintentar',
                    onBoton: _cargar,
                  ),
                  _Estado.vacio => EstadoMensaje(
                    icono: Icons.search_off_rounded,
                    colorIcono: context.colores.primary,
                    titulo: 'Esta oferta ya no está disponible',
                    detalle: 'Puede que la institución la haya retirado. Vuelve a la lista y elige otra opción.',
                  ),
                  _Estado.datos => RefreshIndicator(
                    onRefresh: _cargar,
                    child: DetalleOfertaCuerpo(oferta: _oferta, alGuardar: _alternarGuardada),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
