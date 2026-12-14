import 'package:flutter/material.dart';

import '../../core/formato.dart';
import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/oferta.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import '../../widgets/panel_filtros.dart';
import '../../widgets/tarjeta_oferta.dart';
import 'detalle_oferta_screen.dart';
import '../../tema/tema_app.dart';

enum _Estado { cargando, error, vacio, datos }

/// Pantalla «¿Dónde estudiar?».
/// Consume GET /ofertas?carrera=…&presupuesto=…&tipo=…&modalidad=…
///
/// Su State guarda solo lo que comparten varios hijos: el filtro (lo usan el panel
/// y la petición), la lista y el estado de carga. El slider y las tarjetas viven
/// en widgets propios de lib/widgets/.
class DondeEstudiarScreen extends StatefulWidget {
  const DondeEstudiarScreen({super.key, this.servicio, this.api});

  final OfertasService? servicio;
  final ApiSimulada? api;

  @override
  State<DondeEstudiarScreen> createState() => _DondeEstudiarScreenState();
}

class _DondeEstudiarScreenState extends State<DondeEstudiarScreen> with RecargarAlCambiarIdioma {
  // La carrera del filtro es un nombre en el idioma anterior (viene de la API), así
  // que al cambiar de idioma se quita solo ese filtro y se vuelve a pedir la lista.
  @override
  void alCambiarIdioma() => _filtro.carrera == null ? _cargar() : _cambiarFiltro(_filtro.copiar(carrera: null));

  late final OfertasService _servicio = widget.servicio ?? OfertasService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Estado _estado = _Estado.cargando;
  List<Oferta> _ofertas = const [];
  String _mensajeError = '';
  FiltroOfertas _filtro = const FiltroOfertas();

  /// Evita abrir dos detalles con un doble toque.
  bool _abriendoDetalle = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _estado = _Estado.cargando);
    try {
      final ofertas = await _servicio.listar(_filtro);
      if (!mounted) return;
      setState(() {
        _ofertas = ofertas;
        _estado = ofertas.isEmpty ? _Estado.vacio : _Estado.datos;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensaje(context.t);
        _estado = _Estado.error;
      });
    }
  }

  /// Abre el detalle pasando la oferta y espera la oferta actualizada (o null).
  Future<void> _abrirDetalle(Oferta oferta) async {
    if (_abriendoDetalle) return;
    _abriendoDetalle = true;
    final actualizada = await Navigator.of(context).push<Oferta>(
      MaterialPageRoute(
        builder: (_) => DetalleOfertaScreen(oferta: oferta, servicio: _servicio, api: _api),
      ),
    );
    _abriendoDetalle = false;
    if (!mounted) return; // mounted del State = context.mounted de su context
    // null: volvió sin cambios (o con el gesto antes de cambiar algo).
    if (actualizada == null || actualizada.guardada == oferta.guardada) return;
    setState(() {
      _ofertas = [for (final o in _ofertas) o.id == actualizada.id ? actualizada : o];
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            actualizada.guardada
                ? context.t.quedoEnOpciones(actualizada.institucion)
                : context.t.salioDeOpciones(actualizada.institucion),
          ),
        ),
      );
  }

  void _cambiarFiltro(FiltroOfertas nuevo) {
    _filtro = nuevo;
    _cargar();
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
                titulo: context.t.dondeEstudiarTitulo,
                subtitulo: _api.demo ? context.t.dondeEstudiarSubtitulo : context.t.appDesdeCatacocha,
                accion: MenuModoDemo(api: _api, alCambiar: _cargar),
              ),
            ),
            Expanded(
              // LayoutBuilder y no MediaQuery: lo que importa es el espacio que le queda a la
              // lista (debajo del encabezado, dentro del riel si lo hay), no el de la ventana.
              // 840 es el inicio de la clase de ventana «expandida»: desde ahí caben el panel
              // de filtros (340) y las tarjetas lado a lado; por debajo, los filtros van arriba.
              child: LayoutBuilder(
                builder: (context, medidas) {
                  final panel = PanelFiltros(
                    filtro: _filtro,
                    carreras: _servicio.carrerasFiltro,
                    alCambiar: _cambiarFiltro,
                  );
                  final resultados = <Widget>[
                    ...switch (_estado) {
                      _Estado.cargando => [
                        for (var i = 0; i < 3; i++)
                          const Padding(padding: EdgeInsets.only(bottom: 14), child: EsqueletoTarjetaOferta()),
                      ],
                      _Estado.error => [
                        EstadoMensaje(
                          icono: Icons.wifi_off_rounded,
                          titulo: _mensajeError,
                          detalle: context.t.errorOfertas,
                          etiquetaBoton: context.t.reintentar,
                          onBoton: _cargar,
                        ),
                      ],
                      _Estado.vacio => [
                        // El contador también aparece con 0 («Ninguna opción»): así el plural se ve con 0, 1 y varias.
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, left: 4),
                          child: Text(context.t.nOpciones(0), style: SendaTexto.titulo(context, size: 18)),
                        ),
                        EstadoMensaje(
                          icono: Icons.search_off_rounded,
                          colorIcono: context.colores.primary,
                          titulo: context.t.sinOfertasTitulo,
                          detalle: context.t.sinOfertasDetalle,
                          etiquetaBoton: context.t.quitarFiltros,
                          onBoton: () => _cambiarFiltro(const FiltroOfertas()),
                        ),
                      ],
                      _Estado.datos => [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, left: 4),
                          child: Text(
                            context.t.nOpciones(_ofertas.length),
                            style: SendaTexto.titulo(context, size: 18),
                          ),
                        ),
                        for (final o in _ofertas)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: TarjetaOferta(oferta: o, alTocar: () => _abrirDetalle(o)),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            context.t.avisoColegiatura(mesConsulta(_ofertas.first.fechaConsulta, context.idioma)),
                            textAlign: TextAlign.center,
                            style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
                          ),
                        ),
                      ],
                    },
                  ];
                  if (medidas.maxWidth < 840) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [panel, const SizedBox(height: 14), ...resultados],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 340,
                        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 8, 24), children: [panel]),
                      ),
                      Expanded(
                        child: ListView(padding: const EdgeInsets.fromLTRB(8, 8, 16, 24), children: resultados),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
