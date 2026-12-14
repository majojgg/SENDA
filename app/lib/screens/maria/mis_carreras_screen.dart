import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/riasec.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/perfil.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import 'ficha_carrera_screen.dart';
import '../../tema/tema_app.dart';

enum _Estado { cargando, error, vacio, datos }

/// Pantalla de María Guanca: «Mis carreras».
/// Consume GET /perfil/{codigo} y muestra el radar RIASEC y el top 3 de carreras.
class MisCarrerasScreen extends StatefulWidget {
  const MisCarrerasScreen({
    super.key,
    this.servicio,
    this.api,
    this.codigo = 'EST-0231',
  });

  final PerfilService? servicio;
  final ApiSimulada? api;
  final String codigo;

  @override
  State<MisCarrerasScreen> createState() => _MisCarrerasScreenState();
}

class _MisCarrerasScreenState extends State<MisCarrerasScreen> with RecargarAlCambiarIdioma {
  @override
  void alCambiarIdioma() => _cargar();

  late final PerfilService _servicio = widget.servicio ?? PerfilService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Estado _estado = _Estado.cargando;
  PerfilRiasec? _perfil;
  String _mensajeError = '';

  /// Ids de las carreras marcadas como favoritas. Vive aquí, y no en la lista,
  /// para que no se pierda cuando la pantalla vuelve a cargar al cambiar de idioma.
  final Set<String> _favoritas = {};

  void _alternarFavorita(String id) {
    setState(() {
      if (!_favoritas.remove(id)) _favoritas.add(id);
    });
  }

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _estado = _Estado.cargando);
    try {
      final perfil = await _servicio.obtenerPerfil(widget.codigo);
      if (!mounted) return;
      setState(() {
        _perfil = perfil;
        _estado = perfil.estaVacio ? _Estado.vacio : _Estado.datos;
      });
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 0),
              child: EncabezadoPantalla(
                titulo: context.t.misCarrerasEncabezado,
                subtitulo: context.t.misCarrerasSubtitulo,
                arriba: Align(
                  alignment: Alignment.centerLeft,
                  child: Etiqueta(
                    context.t.preliminar,
                    fondo: context.acentos.fondo(Acento.amarillo),
                    color: context.acentos.texto(Acento.amarillo),
                  ),
                ),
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
              Text(context.t.misCarrerasCargando),
            ],
          ),
        );
      case _Estado.error:
        return EstadoMensaje(
          icono: Icons.wifi_off_rounded,
          titulo: context.t.misCarrerasError,
          detalle: context.t.revisaInternet(_mensajeError),
          etiquetaBoton: context.t.reintentar,
          onBoton: _cargar,
        );
      case _Estado.vacio:
        return EstadoMensaje(
          mostrarBrote: true,
          titulo: context.t.misCarrerasVacioTitulo,
          detalle: context.t.misCarrerasVacioDetalle,
        );
      case _Estado.datos:
        return RefreshIndicator(
          onRefresh: _cargar,
          child: _Datos(
            perfil: _perfil!,
            favoritas: _favoritas,
            alAlternar: _alternarFavorita,
          ),
        );
    }
  }
}

class _Datos extends StatelessWidget {
  const _Datos({required this.perfil, required this.favoritas, required this.alAlternar});
  final PerfilRiasec perfil;
  final Set<String> favoritas;
  final ValueChanged<String> alAlternar;

  @override
  Widget build(BuildContext context) {
    final dominante = tipoPorLetra(perfil.dominante ?? 'I');
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _TarjetaRadar(perfil: perfil, dominante: dominante),
        const SizedBox(height: 16),
        Text(context.t.tuTop3, style: SendaTexto.titulo(context, size: 20)),
        const SizedBox(height: 4),
        // Plural ICU del ARB: 0, 1 y varias.
        Text(
          context.t.carrerasFavoritas(perfil.top3.where((c) => favoritas.contains(c.id)).length),
          style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < perfil.top3.length; i++) ...[
          _TarjetaCarrera(
            posicion: i + 1,
            carrera: perfil.top3[i],
            favorita: favoritas.contains(perfil.top3[i].id),
            alAlternar: () => alAlternar(perfil.top3[i].id),
          ),
          const SizedBox(height: 14),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            context.t.misCarrerasAviso,
            textAlign: TextAlign.center,
            style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _TarjetaRadar extends StatelessWidget {
  const _TarjetaRadar({required this.perfil, required this.dominante});
  final PerfilRiasec perfil;
  final TipoRiasec dominante;

  @override
  Widget build(BuildContext context) {
    final puntajes = perfil.puntajes!;
    return TarjetaSenda(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: context.t.eresMas,
                    children: [
                      TextSpan(text: dominante.adjetivo(context.t), style: TextStyle(color: context.acentos.texto(dominante.acento))),
                    ],
                  ),
                  style: SendaTexto.titulo(context, size: 24),
                ),
              ),
              Etiqueta(
                context.t.sesionesDeTotal(perfil.sesionesCompletadas, perfil.totalSesiones),
                fondo: context.acentos.fondo(Acento.amarillo),
                color: context.acentos.texto(Acento.amarillo),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.t.perfilSeCompleta,
            style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
          ),
          SizedBox(
            height: 310,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: _Radar(puntajes: puntajes),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tipo in tiposRiasec)
                Etiqueta(
                  '${tipo.letra} ${puntajes[tipo.letra]?.round() ?? 0}',
                  fondo: context.acentos.fondo(tipo.acento),
                  color: context.acentos.texto(tipo.acento),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Radar extends StatelessWidget {
  const _Radar({required this.puntajes});
  final Map<String, double> puntajes;

  @override
  Widget build(BuildContext context) {
    return RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        tickCount: 3,
        // transparent no es un color de la paleta: oculta la escala fija del radar.
        ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
        radarBorderData: BorderSide(color: context.colores.outlineVariant, width: 2),
        gridBorderData: BorderSide(color: context.colores.outlineVariant, width: 1.5),
        tickBorderData: BorderSide(color: context.colores.outlineVariant, width: 1),
        titlePositionPercentageOffset: 0.2,
        getTitle: (indice, _) {
          final tipo = tiposRiasec[indice];
          return RadarChartTitle(
            text: '',
            children: [
              TextSpan(
                text: tipo.nombre(context.t),
                style: SendaTexto.titulo(context, size: 12, color: context.acentos.texto(tipo.acento)),
              ),
            ],
          );
        },
        dataSets: [
          // Fija la escala del radar en 0–100 (no se dibuja).
          RadarDataSet(
            dataEntries: List.filled(6, const RadarEntry(value: 100)),
            fillColor: Colors.transparent,
            borderColor: Colors.transparent,
            borderWidth: 0,
            entryRadius: 0,
          ),
          RadarDataSet(
            dataEntries: [
              for (final tipo in tiposRiasec) RadarEntry(value: puntajes[tipo.letra] ?? 0),
            ],
            fillColor: context.colores.secondary.withValues(alpha: 0.45),
            borderColor: context.colores.primary,
            borderWidth: 3,
            entryRadius: 3,
          ),
        ],
      ),
    );
  }
}

class _TarjetaCarrera extends StatelessWidget {
  const _TarjetaCarrera({
    required this.posicion,
    required this.carrera,
    required this.favorita,
    required this.alAlternar,
  });
  final int posicion;
  final CarreraRecomendada carrera;
  final bool favorita;
  final VoidCallback alAlternar;

  @override
  Widget build(BuildContext context) {
    return TarjetaSenda(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => FichaCarreraScreen(idCarrera: carrera.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.colores.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text('#$posicion', style: SendaTexto.titulo(context, size: 18, color: context.colores.primary)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(carrera.nombre, style: SendaTexto.titulo(context, size: 18)),
                    Text(
                      context.t.semestres(carrera.semestres),
                      style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text('${carrera.afinidad}%', style: SendaTexto.titulo(context, size: 26, color: context.colores.primary)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: carrera.afinidad / 100,
              minHeight: 10,
              backgroundColor: context.colores.secondaryContainer,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colores.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BroteAvatar(tamano: 34),
                const SizedBox(width: 10),
                Expanded(child: Text(carrera.explicacion, style: SendaTexto.cuerpo(size: 14, peso: 600))),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              tooltip: favorita
                  ? context.t.quitarFavorita(carrera.nombre)
                  : context.t.marcarFavorita(carrera.nombre),
              onPressed: alAlternar,
              icon: Icon(
                favorita ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: context.colores.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
