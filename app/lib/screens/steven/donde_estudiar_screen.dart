import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/oferta.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import '../../widgets/panel_filtros.dart';
import '../../widgets/tarjeta_oferta.dart';
import 'detalle_oferta_screen.dart';
import 'donde_estudiar_view_model.dart';
import '../../tema/tema_app.dart';

/// Pantalla «¿Dónde estudiar?».
/// Consume GET /ofertas?carrera=…&presupuesto=…&tipo=…&modalidad=…
///
/// La vista solo dibuja: el filtro, la lista y el estado de carga viven en
/// [DondeEstudiarViewModel], que se entrega con Provider.
class DondeEstudiarScreen extends StatelessWidget {
  const DondeEstudiarScreen({super.key, this.servicio, this.api});

  final OfertasService? servicio;
  final ApiSimulada? api;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DondeEstudiarViewModel(servicio ?? OfertasService())..cargar(),
      child: _Vista(api: api ?? ApiSimulada.instancia),
    );
  }
}

class _Vista extends StatefulWidget {
  const _Vista({required this.api});
  final ApiSimulada api;

  @override
  State<_Vista> createState() => _VistaState();
}

class _VistaState extends State<_Vista> {
  /// Evita abrir dos detalles con un doble toque.
  bool _abriendoDetalle = false;

  /// Abre el detalle pasando la oferta y espera la oferta actualizada (o null).
  Future<void> _abrirDetalle(Oferta oferta) async {
    if (_abriendoDetalle) return;
    _abriendoDetalle = true;
    final vm = context.read<DondeEstudiarViewModel>();
    final actualizada = await Navigator.of(context).push<Oferta>(
      MaterialPageRoute(
        builder: (_) => DetalleOfertaScreen(oferta: oferta, servicio: vm.servicio, api: widget.api),
      ),
    );
    _abriendoDetalle = false;
    if (!mounted) return; // mounted del State = context.mounted de su context
    // null: volvió sin cambios (o con el gesto antes de cambiar algo).
    if (actualizada == null || actualizada.guardada == oferta.guardada) return;
    vm.reemplazar(actualizada);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            actualizada.guardada
                ? '${actualizada.institucion} quedó en tus opciones'
                : '${actualizada.institucion} salió de tus opciones',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // watch en build para redibujar; read dentro de los callbacks.
    final vm = context.watch<DondeEstudiarViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 0),
              child: EncabezadoPantalla(
                titulo: '¿Dónde estudiar?',
                subtitulo: 'Pantalla 1 de Steven · desde Catacocha',
                accion: MenuModoDemo(api: widget.api, alCambiar: () => context.read<DondeEstudiarViewModel>().cargar()),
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
                    filtro: vm.filtro,
                    alCambiar: (f) => context.read<DondeEstudiarViewModel>().cambiarFiltro(f),
                  );
                  final resultados = <Widget>[
                    ...switch (vm.estado) {
                      EstadoLista.cargando => [
                        for (var i = 0; i < 3; i++)
                          const Padding(padding: EdgeInsets.only(bottom: 14), child: EsqueletoTarjetaOferta()),
                      ],
                      EstadoLista.error => [
                        EstadoMensaje(
                          icono: Icons.wifi_off_rounded,
                          titulo: vm.mensajeError,
                          detalle: 'No pudimos traer las ofertas. Revisa tu internet y vuelve a intentarlo.',
                          etiquetaBoton: 'Reintentar',
                          onBoton: () => context.read<DondeEstudiarViewModel>().cargar(),
                        ),
                      ],
                      EstadoLista.vacio => [
                        EstadoMensaje(
                          icono: Icons.search_off_rounded,
                          colorIcono: context.colores.primary,
                          titulo: 'No hay ofertas con ese presupuesto',
                          detalle: 'Sube el presupuesto o quita algún filtro para ver más opciones.',
                          etiquetaBoton: 'Quitar filtros',
                          onBoton: () => context.read<DondeEstudiarViewModel>().cambiarFiltro(const FiltroOfertas()),
                        ),
                      ],
                      EstadoLista.datos => [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, left: 4),
                          child: Text(
                            '${vm.ofertas.length} ${vm.ofertas.length == 1 ? 'opción' : 'opciones'}',
                            style: SendaTexto.titulo(size: 18),
                          ),
                        ),
                        for (final o in vm.ofertas)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: TarjetaOferta(oferta: o, alTocar: () => _abrirDetalle(o)),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'Solo colegiatura: no incluye transporte, vivienda ni materiales. '
                            'Datos consultados en nov-2026; confírmalos en cada institución.',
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
