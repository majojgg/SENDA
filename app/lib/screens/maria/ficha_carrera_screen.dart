import 'package:flutter/material.dart';

import '../../core/idioma.dart';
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

class _FichaCarreraScreenState extends State<FichaCarreraScreen> with RecargarAlCambiarIdioma {
  @override
  void alCambiarIdioma() => _cargar();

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
        _mensajeError = e.mensaje(context.t);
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
                titulo: context.t.fichaTitulo,
                subtitulo: context.t.fichaSubtitulo,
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
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(context.t.fichaCargando),
            ],
          ),
        );
      case _Estado.error:
        return EstadoMensaje(
          icono: Icons.wifi_off_rounded,
          titulo: context.t.fichaError,
          detalle: context.t.revisaInternet(_mensajeError),
          etiquetaBoton: context.t.reintentar,
          onBoton: _cargar,
        );
      case _Estado.vacio:
        return EstadoMensaje(
          mostrarBrote: true,
          titulo: context.t.fichaVacioTitulo,
          detalle: context.t.fichaVacioDetalle,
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
                context.t.fichaEtiqueta,
                style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.acentos.texto(Acento.lila)),
              ),
              const SizedBox(height: 4),
              Text(ficha.nombre, style: SendaTexto.titulo(context, size: 30, color: context.acentos.texto(Acento.lila))),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _Dato(valor: '${ficha.afinidad}%', titulo: context.t.afinidad)),
                  const SizedBox(width: 8),
                  Expanded(child: _Dato(valor: '${ficha.semestres}', titulo: context.t.semestresRotulo(ficha.semestres))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Dato(
                      valor: ficha.perfilIdeal == null ? context.t.porDefinir : ficha.perfilIdeal!.split('').join('·'),
                      titulo: context.t.perfilIdeal,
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
                      context.t.broteDicePorQue,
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
                Text(context.t.queSeEstudia, style: SendaTexto.titulo(context, size: 18)),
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
              Text(context.t.dondeSeEstudiaLoja, style: SendaTexto.titulo(context, size: 18)),
              const SizedBox(height: 10),
              if (ficha.dondeEstudiar.isEmpty)
                Text(context.t.consultar, style: SendaTexto.cuerpo(size: 15, color: context.colores.onSurfaceVariant))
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
            context.t.fichaAviso,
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
            style: SendaTexto.titulo(context, size: chico ? 14 : 22, color: context.acentos.texto(Acento.lila)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(titulo, style: SendaTexto.cuerpo(size: 12, peso: 800, color: context.acentos.texto(Acento.lila))),
        ],
      ),
    );
  }
}
