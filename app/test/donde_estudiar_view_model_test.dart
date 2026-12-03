import 'package:flutter_test/flutter_test.dart';
import 'package:senda/models/oferta.dart';
import 'package:senda/screens/integrantes.dart';
import 'package:senda/screens/steven/donde_estudiar_view_model.dart';
import 'package:senda/services/servicios.dart';

/// Repositorio falso: responde al instante con lo que la prueba le diga, sin red.
class _OfertasFalsas implements OfertasService {
  List<Oferta> ofertas = const [ofertaEjemplo];
  bool sinConexion = false;
  FiltroOfertas? ultimoFiltro;

  @override
  Future<List<Oferta>> listar(FiltroOfertas filtro) async {
    ultimoFiltro = filtro;
    if (sinConexion) throw const ApiException('Sin conexión');
    return ofertas;
  }

  @override
  Future<Oferta> detalle(String id) async => ofertaEjemplo;

  @override
  Future<Oferta> guardar(String id, bool guardada) async => ofertaEjemplo.copiar(guardada: guardada);
}

void main() {
  late _OfertasFalsas falso;
  late DondeEstudiarViewModel vm;

  setUp(() {
    falso = _OfertasFalsas();
    vm = DondeEstudiarViewModel(falso);
  });

  test('pasa de cargando a datos y avisa a la vista', () async {
    final estados = <EstadoLista>[];
    vm.addListener(() => estados.add(vm.estado));
    await vm.cargar();
    expect(estados, [EstadoLista.cargando, EstadoLista.datos]);
    expect(vm.ofertas.single.id, ofertaEjemplo.id);
  });

  test('lista vacía y falta de conexión', () async {
    falso.ofertas = const [];
    await vm.cargar();
    expect(vm.estado, EstadoLista.vacio);

    falso.sinConexion = true;
    await vm.cargar();
    expect(vm.estado, EstadoLista.error);
    expect(vm.mensajeError, 'Sin conexión');
  });

  test('cambiar el filtro vuelve a pedir la lista con ese filtro', () async {
    await vm.cambiarFiltro(const FiltroOfertas(tipo: 'publica'));
    expect(falso.ultimoFiltro?.tipo, 'publica');
  });

  test('reemplaza la oferta que vuelve del detalle', () async {
    await vm.cargar();
    vm.reemplazar(ofertaEjemplo.copiar(guardada: true));
    expect(vm.ofertas.single.guardada, isTrue);
  });

  test('una respuesta que llega tarde no rompe la pantalla cerrada', () async {
    final pendiente = vm.cargar();
    vm.dispose();
    await expectLater(pendiente, completes);
  });
}
