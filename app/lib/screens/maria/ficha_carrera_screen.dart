import 'package:flutter/material.dart';

import '../../core/riasec.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/ficha.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import '../../tema/tema_app.dart';

enum _Estado { cargando, error, vacio, datos }

/// Pantalla 2 de María Guanca: «Ficha de carrera».
/// Consume GET /carreras/{id}: afinidad, semestres, perfil ideal, por qué para ti,
/// qué se estudia y dónde. Si la ficha no existe (404) muestra el estado vacío.
class FichaCarreraScreen extends StatefulWidget {
  const FichaCarreraScreen({
    super.key,
    this.servicio,
    this.api,
    this.idCarrera = 'arquitectura',
  });

  final FichaService? servicio;
  final ApiSimulada? api;
  final String idCarrera;

  @override
  State<FichaCarreraScreen> createState() => _FichaCarreraScreenState();
}

class _FichaCarreraScreenState extends State<FichaCarreraScreen> {
  late final FichaService _servicio = widget.servicio ?? FichaService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Estado _estado = _Estado.cargando;
  FichaCarrera? _ficha;
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _estado = _Estado.cargando);
    try {
      final ficha = await _servicio.obtener(widget.idCarrera);
      if (!mounted) return;
      setState(() {
        _ficha = ficha;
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
                titulo: 'Ficha de carrera',
                subtitulo: 'Pantalla 2 de María · Ficha de carrera',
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
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Brote está abriendo la ficha…'),
            ],
          ),
        );
      case _Estado.error:
        return EstadoMensaje(
          icono: Icons.wifi_off_rounded,
          titulo: 'No pude abrir la ficha',
          detalle: '$_mensajeError. Revisa tu internet y vuelve a intentarlo.',
          etiquetaBoton: 'Reintentar',
          onBoton: _cargar,
        );
      case _Estado.vacio:
        return const EstadoMensaje(
          mostrarBrote: true,
          titulo: 'Esta ficha todavía no está disponible',
          detalle: 'Estamos preparando la información de esta carrera. Mientras tanto, mira las otras del top 3.',
        );
      case _Estado.datos:
        return RefreshIndicator(onRefresh: _cargar, child: _Ficha(ficha: _ficha!));
    }
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha({required this.ficha});
  final FichaCarrera ficha;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: context.acentos.fondo(Acento.lila), borderRadius: BorderRadius.circular(24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FICHA DE CARRERA',
                style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.acentos.texto(Acento.lila)),
              ),
              const SizedBox(height: 4),
              Text(ficha.nombre, style: SendaTexto.titulo(size: 30, color: context.acentos.texto(Acento.lila))),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _Dato(valor: '${ficha.afinidad}%', titulo: 'afinidad')),
                  const SizedBox(width: 8),
                  Expanded(child: _Dato(valor: '${ficha.semestres}', titulo: 'semestres')),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Dato(
                      valor: ficha.perfilIdeal == null ? 'Por definir' : ficha.perfilIdeal!.split('').join('·'),
                      titulo: 'perfil ideal',
                      chico: ficha.perfilIdeal == null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: context.acentos.fondo(Acento.amarillo), borderRadius: BorderRadius.circular(22)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BroteAvatar(tamano: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Brote dice: por qué para ti',
                      style: SendaTexto.cuerpo(size: 14, peso: 900, color: context.acentos.texto(Acento.amarillo)),
                    ),
                    const SizedBox(height: 4),
                    Text(ficha.porQue, style: SendaTexto.cuerpo(size: 14, peso: 600, color: context.acentos.texto(Acento.amarillo))),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (ficha.queSeEstudia.isNotEmpty) ...[
          const SizedBox(height: 14),
          TarjetaSenda(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Qué se estudia', style: SendaTexto.titulo(size: 18)),
                const SizedBox(height: 10),
                for (final tema in ficha.queSeEstudia)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: context.colores.primaryContainer, shape: BoxShape.circle),
                          child: Icon(Icons.check_rounded, size: 18, color: context.colores.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(tema, style: SendaTexto.cuerpo(size: 15, peso: 600))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dónde se estudia en Loja', style: SendaTexto.titulo(size: 18)),
              const SizedBox(height: 10),
              if (ficha.dondeEstudiar.isEmpty)
                Text('Consultar', style: SendaTexto.cuerpo(size: 15, color: context.colores.onSurfaceVariant))
              else
                for (final lugar in ficha.dondeEstudiar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: context.acentos.fondo(tiposRiasec.first.acento),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.place_outlined, size: 20, color: context.acentos.texto(tiposRiasec.first.acento)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(lugar, style: SendaTexto.cuerpo(size: 15, peso: 700))),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Senda orienta, no decide. Datos de ejemplo del prototipo; confirma la oferta en cada institución.',
            textAlign: TextAlign.center,
            style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.valor, required this.titulo, this.chico = false});
  final String valor;
  final String titulo;
  final bool chico;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(color: context.colores.surfaceContainerLow.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: SendaTexto.titulo(size: chico ? 14 : 22, color: context.acentos.texto(Acento.lila)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(titulo, style: SendaTexto.cuerpo(size: 12, peso: 800, color: context.acentos.texto(Acento.lila))),
        ],
      ),
    );
  }
}
