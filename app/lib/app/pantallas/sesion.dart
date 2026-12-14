import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import '../datos/almacen.dart';
import '../datos/catalogo.dart';
import '../datos/motor.dart';
import '../estado.dart';

Future<void> abrirSesion(BuildContext context, int numero) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PantallaSesion(numero: numero)));

const _estilos = [
  (Acento.celeste, Icons.favorite_border_rounded),
  (Acento.lila, Icons.star_border_rounded),
  (Acento.durazno, Icons.spa_outlined),
  (Acento.amarillo, Icons.bolt_rounded),
];

/// Pantalla 4 del prototipo: la sesión con Brote en modo guiado (sin IA).
class PantallaSesion extends StatefulWidget {
  const PantallaSesion({super.key, required this.numero});
  final int numero;

  @override
  State<PantallaSesion> createState() => _PantallaSesionState();
}

class _PantallaSesionState extends State<PantallaSesion> {
  final _texto = TextEditingController();
  final _scroll = ScrollController();
  bool _escribiendo = false;

  @override
  void dispose() {
    _texto.dispose();
    _scroll.dispose();
    super.dispose();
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

  Future<void> _elegir(Pregunta p, Opcion o) async {
    final datos = Senda.de(context).datos;
    datos.respuestas[p.id] = o.id;
    datos.marcarHoy();
    await datos.guardar();
    _irAlFinal();
  }

  /// Texto libre: si es una de las opciones, cuenta como respuesta; si no, se anota.
  Future<void> _enviar(Pregunta p) async {
    final texto = _texto.text.trim();
    if (texto.isEmpty) return;
    final estado = Senda.de(context);
    _texto.clear();
    for (final o in p.opciones) {
      if (Motor.normalizar(o.texto.en_(context.idioma)) == Motor.normalizar(texto)) return _elegir(p, o);
    }
    final apoyo = estado.motor.esRiesgo(texto);
    estado.datos.comentarios.add(Comentario(sesion: widget.numero, pregunta: p.id, texto: texto, apoyo: apoyo));
    await estado.datos.guardar();
    if (!mounted) return;
    _irAlFinal();
    if (apoyo) await mostrarApoyo(context);
  }

  Future<void> _repetir(Sesion sesion) async {
    final datos = Senda.de(context).datos;
    for (final p in sesion.preguntas) {
      datos.respuestas.remove(p.id);
    }
    datos.comentarios.removeWhere((c) => c.sesion == sesion.numero);
    await datos.guardar();
  }

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final sesion = estado.catalogo.sesiones[widget.numero - 1];
    final idioma = context.idioma;
    final pendiente = estado.motor.siguientePregunta(widget.numero);
    final respondidas = estado.motor.respondidas(widget.numero);

    final mensajes = <(bool, String)>[(true, context.t.appIntroGuiado(sesion.saludo.en_(idioma)))];
    for (final p in sesion.preguntas) {
      final elegida = p.opcion(estado.datos.respuestas[p.id]);
      if (elegida == null && p.id != pendiente?.id) continue;
      mensajes.add((true, p.texto.en_(idioma)));
      for (final c in estado.datos.comentarios.where((c) => c.pregunta == p.id)) {
        mensajes.add((false, c.texto));
        mensajes.add((true, c.apoyo ? context.t.appMensajeApoyo : context.t.appAnotado));
      }
      if (elegida != null) mensajes.add((false, elegida.texto.en_(idioma)));
    }
    if (pendiente == null) mensajes.add((true, context.t.appSesionTerminada));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: LayoutBuilder(
              builder: (context, medidas) => Column(
                children: [
                  BarraCerrar(
                    progreso: respondidas / sesion.preguntas.length,
                    etiquetaProgreso: context.t.progresoSesion,
                    accion: const BotonApoyo(),
                  ),
                  Expanded(
                    child: ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              context.t.sesionNDeTotal(sesion.numero, 5).toUpperCase(),
                              style: SendaTexto.cuerpo(
                                size: 13,
                                peso: 900,
                                color: context.colores.primary,
                              ).copyWith(letterSpacing: 0.6),
                            ),
                            Text(
                              sesion.titulo.en_(idioma),
                              style: SendaTexto.cuerpo(size: 13, peso: 800, color: context.colores.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.acentos.fondo(Acento.amarillo),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.wifi_off_rounded, size: 20, color: context.acentos.texto(Acento.amarillo)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  context.t.appModoGuiado,
                                  style: SendaTexto.cuerpo(
                                    size: 13,
                                    peso: 800,
                                    color: context.acentos.texto(Acento.amarillo),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < mensajes.length; i++) ...[
                          const SizedBox(height: 10),
                          _Globo(
                            deBrote: mensajes[i].$1,
                            texto: mensajes[i].$2,
                            conAvatar: mensajes[i].$1 && (i == 0 || !mensajes[i - 1].$1),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: medidas.maxHeight * 0.5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: context.colores.outlineVariant, width: 2)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: pendiente == null ? _cierre(sesion) : _opciones(pendiente),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _opciones(Pregunta p) {
    return Column(
      children: [
        for (var i = 0; i < p.opciones.length; i++) ...[
          OpcionColor(
            texto: p.opciones[i].texto.en_(context.idioma),
            acento: _estilos[i % 4].$1,
            icono: _estilos[i % 4].$2,
            alTocar: () => _elegir(p, p.opciones[i]),
          ),
          const SizedBox(height: 12),
        ],
        if (!_escribiendo)
          TextButton.icon(
            onPressed: () => setState(() => _escribiendo = true),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(context.t.appContarAlgo),
          )
        else
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _texto,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _enviar(p),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: context.t.escribeRespuesta,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: context.t.enviar,
                onPressed: () => _enviar(p),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
      ],
    );
  }

  Widget _cierre(Sesion sesion) {
    final estado = Senda.de(context);
    void volver(int pestana) {
      estado.pestana.value = pestana;
      Navigator.of(context).popUntil((r) => r.isFirst);
    }

    return Column(
      children: [
        BotonSenda(context.t.appVerPerfil, alTocar: () => volver(2)),
        const SizedBox(height: 12),
        BotonSenda(context.t.appVolverSenda, secundario: true, alTocar: () => volver(0)),
        const SizedBox(height: 6),
        TextButton(onPressed: () => _repetir(sesion), child: Text(context.t.appRepetirSesion)),
      ],
    );
  }
}

class _Globo extends StatelessWidget {
  const _Globo({required this.deBrote, required this.texto, required this.conAvatar});
  final bool deBrote;
  final String texto;
  final bool conAvatar;

  @override
  Widget build(BuildContext context) {
    final globo = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: deBrote ? context.colores.surfaceContainerLow : context.colores.primary,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(24),
          topRight: const Radius.circular(24),
          bottomLeft: Radius.circular(deBrote ? 6 : 24),
          bottomRight: Radius.circular(deBrote ? 24 : 6),
        ),
        border: Border.all(color: deBrote ? context.colores.outlineVariant : context.colores.primary, width: 2),
      ),
      child: Text(
        texto,
        style: SendaTexto.cuerpo(
          size: 15,
          peso: 700,
          altura: 1.4,
          color: deBrote ? context.colores.onSurface : context.colores.onPrimary,
        ),
      ),
    );
    return Row(
      mainAxisAlignment: deBrote ? MainAxisAlignment.start : MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (deBrote) ...[
          if (conAvatar) const BroteAvatar(tamano: 40) else const SizedBox(width: 40),
          const SizedBox(width: 10),
        ] else
          const SizedBox(width: 48),
        Flexible(child: globo),
        if (deBrote) const SizedBox(width: 24),
      ],
    );
  }
}
