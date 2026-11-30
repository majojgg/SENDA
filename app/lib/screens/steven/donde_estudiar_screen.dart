import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/oferta.dart';
import '../../services/api_simulada.dart';
import '../../services/servicios.dart';
import 'detalle_oferta_screen.dart';

enum _Estado { cargando, error, vacio, datos }

const _presupuestoMaximo = 2000.0;

/// Carreras que se pueden filtrar (coinciden con el campo `carrera` de D4).
const _carreras = <String>[
  'Psicología Clínica',
  'Marketing',
  'Ingeniería en Sistemas de Información',
  'Derecho',
  'Contabilidad',
  'Agroecología',
  'Mecánica Automotriz',
  'Procesamiento de Alimentos',
  'Educación Básica',
  'Promoción Social Comunitaria',
  'Gestión Cultural',
];

/// Pantalla de Steven Chininin: «¿Dónde estudiar?».
/// Consume GET /ofertas?carrera=…&presupuesto=…&tipo=…&modalidad=…
class DondeEstudiarScreen extends StatefulWidget {
  const DondeEstudiarScreen({super.key, this.servicio, this.api});

  final OfertasService? servicio;
  final ApiSimulada? api;

  @override
  State<DondeEstudiarScreen> createState() => _DondeEstudiarScreenState();
}

class _DondeEstudiarScreenState extends State<DondeEstudiarScreen> {
  late final OfertasService _servicio = widget.servicio ?? OfertasService();
  late final ApiSimulada _api = widget.api ?? ApiSimulada.instancia;

  _Estado _estado = _Estado.cargando;
  List<Oferta> _ofertas = const [];
  String _mensajeError = '';

  FiltroOfertas _filtro = const FiltroOfertas();
  double _presupuesto = _presupuestoMaximo;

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
        _mensajeError = e.mensaje;
        _estado = _Estado.error;
      });
    }
  }

  /// Evita abrir dos detalles con un doble toque.
  bool _abriendoDetalle = false;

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
      ..showSnackBar(SnackBar(
        content: Text(actualizada.guardada
            ? '${actualizada.institucion} quedó en tus opciones'
            : '${actualizada.institucion} salió de tus opciones'),
      ));
  }

  void _cambiarFiltro(FiltroOfertas nuevo) {
    _filtro = nuevo;
    _cargar();
  }

  void _quitarFiltros() {
    setState(() => _presupuesto = _presupuestoMaximo);
    _cambiarFiltro(const FiltroOfertas());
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
                titulo: '¿Dónde estudiar?',
                subtitulo: 'Pantalla 1 de Steven · desde Catacocha',
                accion: MenuModoDemo(api: _api, alCambiar: _cargar),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _panelFiltros(),
                  const SizedBox(height: 14),
                  ..._resultados(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panelFiltros() {
    final sinLimite = _presupuesto >= _presupuestoMaximo;
    return TarjetaSenda(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Carrera', style: SendaTexto.cuerpo(size: 12, peso: 900, color: SendaColores.textoSuave)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String?>(
            initialValue: _filtro.carrera,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: SendaColores.crema,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: SendaColores.borde, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: SendaColores.borde, width: 2),
              ),
            ),
            style: SendaTexto.cuerpo(size: 15, peso: 700),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('Todas las carreras')),
              for (final c in _carreras) DropdownMenuItem<String?>(value: c, child: Text(c)),
            ],
            onChanged: (valor) => _cambiarFiltro(_filtro.copiar(carrera: valor)),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Presupuesto por semestre',
                  style: SendaTexto.cuerpo(size: 12, peso: 900, color: SendaColores.textoSuave),
                ),
              ),
              Text(
                sinLimite ? 'Sin límite' : 'Hasta ${usd(_presupuesto)}',
                style: SendaTexto.cuerpo(size: 14, peso: 800, color: SendaColores.hoja),
              ),
            ],
          ),
          Slider(
            value: _presupuesto,
            min: 0,
            max: _presupuestoMaximo,
            divisions: 20,
            label: sinLimite ? 'Sin límite' : usd(_presupuesto),
            onChanged: (v) => setState(() => _presupuesto = v),
            onChangeEnd: (v) => _cambiarFiltro(
              _filtro.copiar(presupuesto: v >= _presupuestoMaximo ? null : v),
            ),
          ),
          Text('Tipo de institución', style: SendaTexto.cuerpo(size: 12, peso: 900, color: SendaColores.textoSuave)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _chip('Pública', _filtro.tipo == 'publica',
                  () => _cambiarFiltro(_filtro.copiar(tipo: _filtro.tipo == 'publica' ? null : 'publica'))),
              _chip('Particular', _filtro.tipo == 'particular',
                  () => _cambiarFiltro(_filtro.copiar(tipo: _filtro.tipo == 'particular' ? null : 'particular'))),
              _chip('Instituto', _filtro.tipo == 'instituto',
                  () => _cambiarFiltro(_filtro.copiar(tipo: _filtro.tipo == 'instituto' ? null : 'instituto'))),
            ],
          ),
          const SizedBox(height: 8),
          Text('Modalidad', style: SendaTexto.cuerpo(size: 12, peso: 900, color: SendaColores.textoSuave)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _chip('Presencial', _filtro.modalidad == 'Presencial',
                  () => _cambiarFiltro(_filtro.copiar(modalidad: _filtro.modalidad == 'Presencial' ? null : 'Presencial'))),
              _chip('En línea', _filtro.modalidad == 'En línea',
                  () => _cambiarFiltro(_filtro.copiar(modalidad: _filtro.modalidad == 'En línea' ? null : 'En línea'))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String texto, bool activo, VoidCallback alTocar) {
    return FilterChip(
      label: Text(texto),
      selected: activo,
      onSelected: (_) => alTocar(),
      showCheckmark: false,
      labelStyle: SendaTexto.cuerpo(
        size: 13,
        peso: 800,
        color: activo ? Colors.white : SendaColores.tinta,
      ),
      backgroundColor: Colors.white,
      selectedColor: SendaColores.hoja,
      side: const BorderSide(color: SendaColores.borde, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  List<Widget> _resultados() {
    switch (_estado) {
      case _Estado.cargando:
        return [for (var i = 0; i < 3; i++) const Padding(padding: EdgeInsets.only(bottom: 14), child: _EsqueletoOferta())];
      case _Estado.error:
        return [
          EstadoMensaje(
            icono: Icons.wifi_off_rounded,
            titulo: _mensajeError,
            detalle: 'No pudimos traer las ofertas. Revisa tu internet y vuelve a intentarlo.',
            etiquetaBoton: 'Reintentar',
            onBoton: _cargar,
          ),
        ];
      case _Estado.vacio:
        return [
          EstadoMensaje(
            icono: Icons.search_off_rounded,
            colorIcono: SendaColores.hoja,
            titulo: 'No hay ofertas con ese presupuesto',
            detalle: 'Sube el presupuesto o quita algún filtro para ver más opciones.',
            etiquetaBoton: 'Quitar filtros',
            onBoton: _quitarFiltros,
          ),
        ];
      case _Estado.datos:
        return [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 4),
            child: Text(
              '${_ofertas.length} ${_ofertas.length == 1 ? 'opción' : 'opciones'}',
              style: SendaTexto.titulo(size: 18),
            ),
          ),
          for (final o in _ofertas)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _TarjetaOferta(oferta: o, alTocar: () => _abrirDetalle(o)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Solo colegiatura: no incluye transporte, vivienda ni materiales. '
              'Datos consultados en nov-2026; confírmalos en cada institución.',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave),
            ),
          ),
        ];
    }
  }
}

class _TarjetaOferta extends StatelessWidget {
  const _TarjetaOferta({required this.oferta, required this.alTocar});
  final Oferta oferta;
  final VoidCallback alTocar;

  (String, Color, Color) get _tipo => switch (oferta.tipo) {
        'publica' => ('Pública', SendaColores.verdeSuave, const Color(0xFF2F7A3A)),
        'particular' => ('Particular', SendaColores.lila, SendaColores.lilaOscuro),
        _ => ('Instituto', SendaColores.celeste, SendaColores.celesteOscuro),
      };

  @override
  Widget build(BuildContext context) {
    final (etiquetaTipo, fondoTipo, colorTipo) = _tipo;
    final costo = oferta.costoSemestre;
    final total = oferta.costoEstimado;
    final distancia = oferta.distanciaKm;
    final bus = oferta.tiempoBusMin;

    final lugar = StringBuffer(oferta.ciudad);
    if (distancia == null) {
      lugar.write(' · distancia: consultar');
    } else if (distancia == 0) {
      lugar.write(' · sin viaje');
    } else {
      lugar.write(' · ${kilometros(distancia)}');
      if (bus != null) lugar.write(' · ${duracionBus(bus)} en bus');
    }

    return TarjetaSenda(
      onTap: alTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(oferta.institucion, style: SendaTexto.titulo(size: 17))),
              const SizedBox(width: 8),
              Etiqueta(etiquetaTipo, fondo: fondoTipo, color: colorTipo),
            ],
          ),
          const SizedBox(height: 4),
          Text(oferta.carrera, style: SendaTexto.cuerpo(size: 15, peso: 800, color: SendaColores.hoja)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 16, color: SendaColores.textoSuave),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  lugar.toString(),
                  style: SendaTexto.cuerpo(size: 13, peso: 700, color: SendaColores.textoSuave),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
              if (oferta.duracionSemestres != null)
                Etiqueta(
                  '${oferta.duracionSemestres} semestres',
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
              if (oferta.guardada)
                const Etiqueta(
                  'En mis opciones',
                  fondo: SendaColores.verdeSuave,
                  color: SendaColores.hoja,
                  icono: Icons.bookmark_rounded,
                ),
            ],
          ),
          const SizedBox(height: 12),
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
          if (oferta.nota != null) ...[
            const SizedBox(height: 10),
            Text(
              oferta.nota!,
              style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave),
            ),
          ],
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

/// Esqueleto (shimmer) de una tarjeta mientras carga.
class _EsqueletoOferta extends StatelessWidget {
  const _EsqueletoOferta();

  @override
  Widget build(BuildContext context) {
    Widget barra(double ancho, double alto) => Container(
          width: ancho,
          height: alto,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
        );

    return Shimmer.fromColors(
      baseColor: SendaColores.borde,
      highlightColor: SendaColores.crema,
      child: TarjetaSenda(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            barra(200, 18),
            const SizedBox(height: 10),
            barra(140, 14),
            const SizedBox(height: 12),
            barra(double.infinity, 12),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: barra(double.infinity, 56)),
                const SizedBox(width: 10),
                Expanded(child: barra(double.infinity, 56)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
