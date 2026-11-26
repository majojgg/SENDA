import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/oferta.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';

enum _Estado { cargando, error, vacio, datos }

/// Pantalla 2 de Steven Chininin: «Detalle de institución».
/// Consume GET /ofertas/{id}: costo por semestre y de la carrera, distancia,
/// tiempo y costo del bus desde Catacocha, descuento, fuente y fecha de consulta.
class DetalleOfertaScreen extends StatefulWidget {
  const DetalleOfertaScreen({
    super.key,
    this.servicio,
    this.api,
    this.idOferta = 'OF-006',
  });

  final OfertasService? servicio;
  final ApiSimulada? api;
  final String idOferta;

  @override
  State<DetalleOfertaScreen> createState() => _DetalleOfertaScreenState();
}

class _DetalleOfertaScreenState extends State<DetalleOfertaScreen> {
  late final OfertasService _servicio = widget.servicio ?? OfertasService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Estado _estado = _Estado.cargando;
  Oferta? _oferta;
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _estado = _Estado.cargando);
    try {
      final oferta = await _servicio.detalle(widget.idOferta);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            Expanded(child: _cuerpo()),
          ],
        ),
      ),
    );
  }

  Widget _cuerpo() {
    switch (_estado) {
      case _Estado.cargando:
        return const _Esqueleto();
      case _Estado.error:
        return EstadoMensaje(
          icono: Icons.wifi_off_rounded,
          titulo: _mensajeError,
          detalle: 'No pudimos traer el detalle. Revisa tu internet y vuelve a intentarlo.',
          etiquetaBoton: 'Reintentar',
          onBoton: _cargar,
        );
      case _Estado.vacio:
        return const EstadoMensaje(
          icono: Icons.search_off_rounded,
          colorIcono: SendaColores.hoja,
          titulo: 'Esta oferta ya no está disponible',
          detalle: 'Puede que la institución la haya retirado. Vuelve a la lista y elige otra opción.',
        );
      case _Estado.datos:
        return RefreshIndicator(onRefresh: _cargar, child: _Detalle(oferta: _oferta!));
    }
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle({required this.oferta});
  final Oferta oferta;

  (String, Color, Color) get _tipo => switch (oferta.tipo) {
        'publica' => ('Pública', SendaColores.verdeSuave, const Color(0xFF2F7A3A)),
        'particular' => ('Particular', SendaColores.lila, SendaColores.lilaOscuro),
        _ => ('Instituto', SendaColores.celeste, SendaColores.celesteOscuro),
      };

  String get _bus {
    final min = oferta.busCostoMin;
    final max = oferta.busCostoMax;
    if (min == null || max == null) return 'Consultar';
    if (max == 0) return 'Sin viaje';
    return 'USD ${min.toStringAsFixed(0)} a ${max.toStringAsFixed(0)} por trayecto';
  }

  @override
  Widget build(BuildContext context) {
    final (etiquetaTipo, fondoTipo, colorTipo) = _tipo;
    final costo = oferta.costoSemestre;
    final total = oferta.costoEstimado;
    final distancia = oferta.distanciaKm;
    final tiempo = oferta.tiempoBusMin;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Etiqueta(etiquetaTipo, fondo: fondoTipo, color: colorTipo),
              const SizedBox(height: 10),
              Text(oferta.institucion, style: SendaTexto.titulo(size: 24)),
              const SizedBox(height: 4),
              Text(oferta.carrera, style: SendaTexto.cuerpo(size: 17, peso: 800, color: SendaColores.hoja)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Etiqueta(
                    oferta.modalidad ?? 'Modalidad: consultar',
                    fondo: SendaColores.menta,
                    color: SendaColores.bosque,
                    icono: Icons.school_outlined,
                  ),
                  Etiqueta(
                    oferta.duracionSemestres == null ? 'Semestres: consultar' : '${oferta.duracionSemestres} semestres',
                    fondo: SendaColores.menta,
                    color: SendaColores.bosque,
                    icono: Icons.schedule_rounded,
                  ),
                  if (oferta.descuentoPaltas != null)
                    Etiqueta(
                      '${oferta.descuentoPaltas} % desc. Paltas',
                      fondo: SendaColores.amarillo,
                      color: SendaColores.amarilloOscuro,
                      icono: Icons.local_offer_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cuánto cuesta', style: SendaTexto.titulo(size: 18)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _Cifra(
                      titulo: 'Por semestre',
                      valor: costo == null ? 'Consultar' : usd(costo),
                      destacado: costo == 0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Cifra(
                      titulo: 'Carrera completa (estimado)',
                      valor: total == null ? 'Consultar' : usd(total),
                      destacado: total == 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Solo colegiatura (costo × semestres): no incluye transporte, vivienda ni materiales.',
                style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cómo llegar desde Catacocha', style: SendaTexto.titulo(size: 18)),
              const SizedBox(height: 10),
              _Fila(icono: Icons.place_outlined, titulo: 'Ciudad', valor: oferta.ciudad),
              _Fila(
                icono: Icons.route_outlined,
                titulo: 'Distancia',
                valor: distancia == null ? 'Consultar' : (distancia == 0 ? 'En Catacocha' : kilometros(distancia)),
              ),
              _Fila(
                icono: Icons.directions_bus_outlined,
                titulo: 'Tiempo en bus',
                valor: tiempo == null ? 'Consultar' : (tiempo == 0 ? 'Sin viaje' : duracionBus(tiempo)),
              ),
              _Fila(icono: Icons.payments_outlined, titulo: 'Costo del bus', valor: _bus),
            ],
          ),
        ),
        if (oferta.nota != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: SendaColores.amarillo, borderRadius: BorderRadius.circular(18)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 20, color: SendaColores.amarilloOscuro),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    oferta.nota!,
                    style: SendaTexto.cuerpo(size: 13, peso: 700, color: SendaColores.amarilloOscuro),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Fuente: ${oferta.fuente} · consultado en ${oferta.fechaConsulta}. Confirma costos y cupos en la institución.',
            textAlign: TextAlign.center,
            style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave),
          ),
        ),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.icono, required this.titulo, required this.valor});
  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: SendaColores.menta, borderRadius: BorderRadius.circular(10)),
            child: Icon(icono, size: 19, color: SendaColores.bosque),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(titulo, style: SendaTexto.cuerpo(size: 14, peso: 700, color: SendaColores.textoSuave))),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: SendaTexto.cuerpo(size: 14, peso: 800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({required this.titulo, required this.valor, this.destacado = false});
  final String titulo;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: destacado ? SendaColores.verdeSuave : SendaColores.menta,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: SendaTexto.cuerpo(size: 11, peso: 800, color: SendaColores.textoSuave)),
          const SizedBox(height: 2),
          Text(valor, style: SendaTexto.titulo(size: 17, color: destacado ? SendaColores.hoja : SendaColores.tinta)),
        ],
      ),
    );
  }
}

/// Esqueleto (shimmer) del detalle mientras carga.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  @override
  Widget build(BuildContext context) {
    Widget bloque(double alto) => Container(
          height: alto,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        );

    return Shimmer.fromColors(
      baseColor: SendaColores.borde,
      highlightColor: SendaColores.crema,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [bloque(150), const SizedBox(height: 14), bloque(130), const SizedBox(height: 14), bloque(170)],
      ),
    );
  }
}
