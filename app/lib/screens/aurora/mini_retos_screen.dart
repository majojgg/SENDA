import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/riasec.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/reto.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import '../../tema/tema_app.dart';

enum _Fase { cargando, error, vacio, retos, enviando, resultado }

/// Pantalla 2 de Aurora Zhuma: «Mini retos de profesiones» (sesión 5).
/// Consume GET /retos para las situaciones y POST /retos/resultado al terminar.
/// Los retos confirman el perfil RIASEC; no lo reemplazan ni deciden por el estudiante.
class MiniRetosScreen extends StatefulWidget {
  const MiniRetosScreen({
    super.key,
    this.servicio,
    this.api,
    this.codigo = 'EST-0231',
  });

  final RetosService? servicio;
  final ApiSimulada? api;
  final String codigo;

  @override
  State<MiniRetosScreen> createState() => _MiniRetosScreenState();
}

class _MiniRetosScreenState extends State<MiniRetosScreen> with RecargarAlCambiarIdioma {
  @override
  void alCambiarIdioma() => _cargar();

  late final RetosService _servicio = widget.servicio ?? RetosService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Fase _fase = _Fase.cargando;
  List<Reto> _retos = const [];
  final List<String> _letras = [];
  ResultadoRetos? _resultado;
  String _mensajeError = '';

  /// Si el error ocurrió al enviar las respuestas, «Reintentar» solo vuelve a enviarlas.
  bool _errorAlEnviar = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _fase = _Fase.cargando;
      _errorAlEnviar = false;
      _letras.clear();
      _resultado = null;
    });
    try {
      final retos = await _servicio.listar();
      if (!mounted) return;
      setState(() {
        _retos = retos;
        _fase = retos.isEmpty ? _Fase.vacio : _Fase.retos;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensaje(context.t);
        _fase = _Fase.error;
      });
    }
  }

  void _elegir(OpcionReto opcion) {
    _letras.add(opcion.letra);
    if (_letras.length < _retos.length) {
      setState(() {});
    } else {
      _enviar();
    }
  }

  Future<void> _enviar() async {
    setState(() {
      _fase = _Fase.enviando;
      _errorAlEnviar = false;
    });
    try {
      final resultado = await _servicio.enviar(widget.codigo, List.of(_letras));
      if (!mounted) return;
      setState(() {
        _resultado = resultado;
        _fase = _Fase.resultado;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensaje(context.t);
        _errorAlEnviar = true;
        _fase = _Fase.error;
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
              padding: EdgeInsets.fromLTRB(12, 12, 8, 0),
              child: EncabezadoPantalla(
                titulo: context.t.miniRetosTitulo,
                subtitulo: context.t.miniRetosSubtitulo,
                accion: MenuModoDemo(api: _api, alCambiar: _cargar),
              ),
            ),
            SizedBox(height: 8),
            Expanded(child: _cuerpo()),
          ],
        ),
      ),
    );
  }

  Widget _cuerpo() {
    switch (_fase) {
      case _Fase.cargando:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(context.t.retosCargando),
            ],
          ),
        );
      case _Fase.enviando:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(context.t.retosEnviando),
            ],
          ),
        );
      case _Fase.error:
        return EstadoMensaje(
          icono: Icons.wifi_off_rounded,
          titulo: context.t.noPuedoConectarme,
          detalle: _errorAlEnviar
              ? context.t.retosErrorEnviar(_mensajeError)
              : context.t.revisaInternet(_mensajeError),
          etiquetaBoton: context.t.reintentar,
          onBoton: _errorAlEnviar ? _enviar : _cargar,
        );
      case _Fase.vacio:
        return EstadoMensaje(
          mostrarBrote: true,
          titulo: context.t.retosVacioTitulo,
          detalle: context.t.retosVacioDetalle,
        );
      case _Fase.retos:
        return _Reto(reto: _retos[_letras.length], numero: _letras.length + 1, total: _retos.length, alElegir: _elegir);
      case _Fase.resultado:
        return _Resultado(resultado: _resultado!, alRepetir: _cargar);
    }
  }
}

const _paletas = [Acento.celeste, Acento.lila, Acento.durazno, Acento.amarillo];

class _Reto extends StatelessWidget {
  const _Reto({required this.reto, required this.numero, required this.total, required this.alElegir});

  final Reto reto;
  final int numero;
  final int total;
  final ValueChanged<OpcionReto> alElegir;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (numero - 1) / total,
            minHeight: 10,
            backgroundColor: context.colores.outlineVariant,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.bolt_rounded, size: 18, color: context.acentos.texto(Acento.lila)),
            const SizedBox(width: 4),
            Text(
              context.t.retoNDeTotal(numero, total),
              style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.acentos.texto(Acento.lila)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TarjetaSenda(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BroteAvatar(tamano: 42),
              const SizedBox(width: 12),
              Expanded(child: Text(reto.enunciado, style: SendaTexto.titulo(context, size: 20))),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < reto.opciones.length; i++) ...[
          Material(
            color: context.acentos.fondo(_paletas[i % _paletas.length]),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => alElegir(reto.opciones[i]),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  reto.opciones[i].texto,
                  style: SendaTexto.cuerpo(size: 16, peso: 800, color: context.acentos.texto(_paletas[i % _paletas.length])),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Resultado extends StatelessWidget {
  const _Resultado({required this.resultado, required this.alRepetir});

  final ResultadoRetos resultado;
  final VoidCallback alRepetir;

  @override
  Widget build(BuildContext context) {
    final dominante = tipoPorLetra(resultado.dominante);
    final total = resultado.conteo.values.fold<int>(0, (a, b) => a + b);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: context.t.hoyElegisteMas,
                  children: [TextSpan(text: dominante.adjetivo(context.t), style: TextStyle(color: context.acentos.texto(dominante.acento)))],
                ),
                style: SendaTexto.titulo(context, size: 24),
              ),
              const SizedBox(height: 14),
              for (final tipo in tiposRiasec)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 104,
                        child: Text(tipo.nombre(context.t), style: SendaTexto.cuerpo(size: 13, peso: 800, color: context.acentos.texto(tipo.acento))),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : (resultado.conteo[tipo.letra] ?? 0) / total,
                            minHeight: 10,
                            color: context.acentos.texto(tipo.acento),
                            backgroundColor: context.acentos.fondo(tipo.acento),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${resultado.conteo[tipo.letra] ?? 0}', style: SendaTexto.cuerpo(size: 13, peso: 800)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: context.colores.secondaryContainer, borderRadius: BorderRadius.circular(20)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BroteAvatar(tamano: 38),
              const SizedBox(width: 10),
              Expanded(child: Text(resultado.mensaje, style: SendaTexto.cuerpo(size: 14, peso: 600))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: alRepetir,
          icon: const Icon(Icons.replay_rounded),
          label: Text(context.t.repetirRetos),
        ),
      ],
    );
  }
}
