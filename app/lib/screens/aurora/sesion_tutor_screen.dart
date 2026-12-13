import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/mensaje.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import '../../tema/tema_app.dart';

/// Pantalla de Aurora Zhuma: «Sesión con el tutor».
/// Consume GET /chat/historial al abrir y POST /chat cada vez que el estudiante responde.
class SesionTutorScreen extends StatefulWidget {
  const SesionTutorScreen({super.key, this.servicio, this.api, this.codigo = 'EST-0231', this.sesion = 4});

  final ChatService? servicio;
  final ApiSimulada? api;
  final String codigo;
  final int sesion;

  @override
  State<SesionTutorScreen> createState() => _SesionTutorScreenState();
}

class _SesionTutorScreenState extends State<SesionTutorScreen> with RecargarAlCambiarIdioma {
  @override
  void alCambiarIdioma() => _cargarHistorial();

  late final ChatService _servicio = widget.servicio ?? ChatService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  final _controlador = TextEditingController();
  final _scroll = ScrollController();

  SesionChat? _sesion;
  final List<MensajeChat> _mensajes = [];
  bool _cargandoHistorial = true;
  bool _tutorEscribiendo = false;

  /// Qué falló y debe repetirse al tocar «Reintentar».
  String? _errorMensaje;
  String? _textoPendiente;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  @override
  void dispose() {
    _controlador.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _cargarHistorial() async {
    setState(() {
      _cargandoHistorial = true;
      _errorMensaje = null;
      _textoPendiente = null;
      _mensajes.clear();
    });
    try {
      final sesion = await _servicio.historial(widget.codigo, widget.sesion);
      if (!mounted) return;
      setState(() {
        _sesion = sesion;
        _mensajes.addAll(sesion.mensajes);
        _cargandoHistorial = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMensaje = e.mensaje(context.t);
        _cargandoHistorial = false;
      });
    }
    _irAlFinal();
  }

  Future<void> _enviar(String texto, {bool yaAgregado = false}) async {
    final limpio = texto.trim();
    if (limpio.isEmpty || _tutorEscribiendo) return;

    setState(() {
      if (!yaAgregado) {
        _mensajes.add(MensajeChat(rol: RolChat.estudiante, texto: limpio));
        _controlador.clear();
      }
      _errorMensaje = null;
      _textoPendiente = null;
      _tutorEscribiendo = true;
    });
    _irAlFinal();

    try {
      final respuesta = await _servicio.enviar(widget.codigo, widget.sesion, limpio);
      if (!mounted) return;
      setState(() {
        _mensajes.add(respuesta);
        _tutorEscribiendo = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMensaje = e.mensaje(context.t);
        _textoPendiente = limpio;
        _tutorEscribiendo = false;
      });
    }
    _irAlFinal();
  }

  void _reintentar() {
    final pendiente = _textoPendiente;
    if (pendiente == null) {
      _cargarHistorial();
    } else {
      _enviar(pendiente, yaAgregado: true);
    }
  }

  void _irAlFinal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  bool get _hayError => _errorMensaje != null;
  bool get _vacio => !_cargandoHistorial && !_hayError && _mensajes.isEmpty;

  List<String> get _opcionesActuales {
    if (_tutorEscribiendo || _hayError || _cargandoHistorial) return const [];
    if (_vacio) return [context.t.estoyListo];
    final ultimo = _mensajes.isEmpty ? null : _mensajes.last;
    return ultimo != null && ultimo.rol == RolChat.tutor ? ultimo.opciones : const [];
  }

  /// Respuestas del estudiante en esta sesión: mueven la barra y el contador con plural.
  int get _respuestas => _mensajes.where((m) => m.rol == RolChat.estudiante).length;

  double get _progreso => (_respuestas / 4).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final sesion = _sesion;
    return Scaffold(
      body: SafeArea(
        // LayoutBuilder porque lo que importa es la altura que le queda al chat (con el
        // teclado abierto o el teléfono horizontal es poca). Por debajo de 560 el
        // encabezado se desplaza junto con los mensajes para que el chat no quede en cero.
        child: LayoutBuilder(
          builder: (context, medidas) {
            final corto = medidas.maxHeight < 560;
            final encabezado = <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 0),
                child: EncabezadoPantalla(
                  titulo: context.t.sesionTutorEncabezado,
                  subtitulo: context.t.sesionTutorSubtitulo,
                  accion: MenuModoDemo(api: _api, alCambiar: _cargarHistorial),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progreso,
                        // Lo que lee el lector de pantalla (TalkBack/VoiceOver), traducido en el ARB.
                        semanticsLabel: context.t.progresoSesion,
                        minHeight: 10,
                        backgroundColor: context.colores.outlineVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.t.sesionNDeTotal(sesion?.sesion ?? widget.sesion, sesion?.totalSesiones ?? 5),
                          style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.colores.primary),
                        ),
                        // Separación mínima: con letra al 200 % los dos textos se tocaban.
                        const SizedBox(width: 8),
                        if (sesion != null)
                          Flexible(
                            child: Text(
                              sesion.titulo,
                              overflow: TextOverflow.ellipsis,
                              style: SendaTexto.cuerpo(size: 12, peso: 700, color: context.colores.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                    // Plural del ARB (respuestasSesion): 0, 1 y varias. Cambia en vivo al responder.
                    if (!_cargandoHistorial && !_hayError) ...[
                      const SizedBox(height: 4),
                      Text(
                        context.t.respuestasSesion(_respuestas),
                        style: SendaTexto.cuerpo(size: 12, peso: 600, color: context.colores.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.acentos.fondo(Acento.celeste),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 16, color: context.acentos.texto(Acento.celeste)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.t.avisoIA,
                              style: SendaTexto.cuerpo(
                                size: 12,
                                peso: 700,
                                color: context.acentos.texto(Acento.celeste),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ];
            return Column(
              children: [
                if (!corto) ...encabezado,
                Expanded(child: _lista(arriba: corto ? encabezado : const [])),
                _zonaRespuesta(altoOpciones: medidas.maxHeight * 0.3),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _lista({List<Widget> arriba = const []}) {
    final sesion = _sesion;
    final elementos = <Widget>[
      ...arriba,
      if (_vacio && sesion != null)
        _Burbuja(
          mensaje: MensajeChat(rol: RolChat.tutor, texto: sesion.saludo),
        ),
      for (final m in _mensajes) _Burbuja(mensaje: m),
      if (_cargandoHistorial || _tutorEscribiendo) const _Escribiendo(),
      if (_hayError) _BurbujaError(mensaje: _errorMensaje!, alReintentar: _reintentar),
    ];

    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      itemCount: elementos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => elementos[i],
    );
  }

  Widget _zonaRespuesta({required double altoOpciones}) {
    final opciones = _opcionesActuales;
    final bloqueado = _tutorEscribiendo || _cargandoHistorial || _hayError;
    return Container(
      decoration: BoxDecoration(
        color: context.colores.surfaceContainerLow,
        border: Border(top: BorderSide(color: context.colores.outlineVariant, width: 2)),
      ),
      padding: EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (opciones.isNotEmpty)
            // Las opciones nunca ocupan más del 30 % del alto; si no caben, se desplazan.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: altoOpciones),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    for (var i = 0; i < opciones.length; i++)
                      _BotonOpcion(
                        texto: opciones[i],
                        estilo: _estilosOpcion[i % _estilosOpcion.length],
                        alTocar: () => _enviar(opciones[i]),
                      ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controlador,
                  enabled: !bloqueado,
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _enviar,
                  style: SendaTexto.cuerpo(size: 15, color: context.colores.onSurface),
                  decoration: InputDecoration(
                    hintText: context.t.escribeRespuesta,
                    filled: true,
                    fillColor: context.colores.surface,
                    contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: context.colores.outlineVariant, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: context.colores.outlineVariant, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: context.colores.primary, width: 2),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              IconButton.filled(
                tooltip: context.t.enviar,
                onPressed: bloqueado ? null : () => _enviar(_controlador.text),
                style: IconButton.styleFrom(
                  backgroundColor: context.colores.primary,
                  disabledBackgroundColor: context.colores.secondary,
                  minimumSize: Size(48, 48),
                ),
                icon: Icon(Icons.send_rounded, color: context.colores.onPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EstiloOpcion {
  const _EstiloOpcion(this.acento, this.icono);
  final Acento acento;
  final IconData icono;
}

const _estilosOpcion = [
  _EstiloOpcion(Acento.celeste, Icons.favorite_border_rounded),
  _EstiloOpcion(Acento.lila, Icons.star_border_rounded),
  _EstiloOpcion(Acento.durazno, Icons.spa_outlined),
  _EstiloOpcion(Acento.amarillo, Icons.bolt_rounded),
];

class _BotonOpcion extends StatelessWidget {
  const _BotonOpcion({required this.texto, required this.estilo, required this.alTocar});
  final String texto;
  final _EstiloOpcion estilo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: context.acentos.fondo(estilo.acento),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.colores.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(estilo.icono, size: 20, color: context.acentos.texto(estilo.acento)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(texto, style: SendaTexto.cuerpo(size: 15, peso: 800))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({required this.mensaje});
  final MensajeChat mensaje;

  @override
  Widget build(BuildContext context) {
    final esTutor = mensaje.rol == RolChat.tutor;
    final ancho = MediaQuery.sizeOf(context).width * 0.74;

    final burbuja = Container(
      constraints: BoxConstraints(maxWidth: ancho),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: esTutor ? context.colores.surfaceContainerLow : context.colores.primary,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: esTutor ? context.colores.outlineVariant : context.colores.primary, width: 2),
      ),
      child: Text(
        mensaje.texto,
        style: SendaTexto.cuerpo(
          size: 15,
          peso: esTutor ? 700 : 600,
          color: esTutor ? context.colores.onSurface : context.colores.onPrimary,
          altura: 1.35,
        ),
      ),
    );

    if (!esTutor) {
      return Align(alignment: Alignment.centerRight, child: burbuja);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const BroteAvatar(tamano: 38),
        const SizedBox(width: 8),
        Flexible(child: burbuja),
      ],
    );
  }
}

/// «Brote está escribiendo…» con tres puntos animados.
class _Escribiendo extends StatefulWidget {
  const _Escribiendo();

  @override
  State<_Escribiendo> createState() => _EscribiendoState();
}

class _EscribiendoState extends State<_Escribiendo> with SingleTickerProviderStateMixin {
  late final AnimationController _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const BroteAvatar(tamano: 38),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: context.colores.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.colores.outlineVariant, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _animacion,
                  builder: (_, _) => Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.colores.primary.withValues(
                              alpha: 0.35 + 0.65 * math.max(0, math.sin((_animacion.value * 2 * math.pi) - i * 0.9)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    context.t.broteEscribiendo,
                    style: SendaTexto.cuerpo(size: 13, peso: 700, color: context.colores.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Burbuja de error con «Reintentar».
class _BurbujaError extends StatelessWidget {
  const _BurbujaError({required this.mensaje, required this.alReintentar});
  final String mensaje;
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const BroteAvatar(tamano: 38),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colores.errorContainer,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.colores.error.withValues(alpha: 0.5), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.chatError(mensaje),
                  style: SendaTexto.cuerpo(size: 14, peso: 700, color: context.colores.onErrorContainer),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: alReintentar,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(context.t.reintentar),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colores.error,
                    side: BorderSide(color: context.colores.error, width: 2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
