import 'package:flutter/material.dart';

import '../models/cita.dart';
import '../services/cita_service.dart';
import '../services/refresh_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/cita_card.dart';
import '../widgets/ui_helpers.dart';
import 'formulario_cita_screen.dart';

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});

  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  static const _filtros = ['Todas', 'Pendiente', 'Completada', 'Cancelada'];

  final _service = CitaService();

  List<Cita> _citas = [];
  bool _cargando = true;
  String? _error;
  String _filtro = 'Todas';

  @override
  void initState() {
    super.initState();
    Actualizador.version.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    Actualizador.version.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    if (_error != null) {
      setState(() {
        _error = null;
        _cargando = true;
      });
    }
    try {
      final datos = await _service.obtenerCitas();
      if (!mounted) return;
      setState(() {
        _citas = datos;
        _cargando = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  List<Cita> get _filtradas {
    if (_filtro == 'Todas') {
      return _citas;
    }
    return _citas.where((c) => c.estado == _filtro).toList();
  }

  List<Cita> get _proximas {
    final lista = _filtradas.where((c) => c.esProxima).toList();
    lista.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    return lista;
  }

  List<Cita> get _anteriores {
    final lista = _filtradas.where((c) => !c.esProxima).toList();
    lista.sort((a, b) => b.fechaHora.compareTo(a.fechaHora));
    return lista;
  }

  void _nueva() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormularioCitaScreen()),
    );
  }

  void _editar(Cita cita) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormularioCitaScreen(cita: cita)),
    );
  }

  Future<void> _eliminar(Cita cita) async {
    final confirmado = await confirmar(
      context,
      titulo: '¿Eliminar esta cita?',
      mensaje: 'Se eliminará la cita "${cita.motivo}".',
    );
    if (!confirmado || !mounted) return;

    try {
      await _service.eliminar(cita.id!);
      Actualizador.notificar();
      if (!mounted) return;
      mostrarMensaje(context, 'Cita eliminada');
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proximas = _proximas;
    final anteriores = _anteriores;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Historial de citas'),
          bottom: TabBar(
            labelColor: AppColors.azul,
            unselectedLabelColor: AppColors.textoSuave,
            indicatorColor: AppColors.menta,
            tabs: [
              Tab(text: 'Próximas (${proximas.length})'),
              Tab(text: 'Anteriores (${anteriores.length})'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _nueva,
          icon: const Icon(Icons.add),
          label: const Text('Nueva cita'),
        ),
        body: _contenido(proximas, anteriores),
      ),
    );
  }

  Widget _contenido(List<Cita> proximas, List<Cita> anteriores) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return EstadoError(mensaje: _error!, onReintentar: _cargar);
    }

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: _filtros.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final filtro = _filtros[i];
              return ChoiceChip(
                label: Text(filtro),
                selected: _filtro == filtro,
                selectedColor: AppColors.menta.withAlpha(120),
                onSelected: (_) => setState(() => _filtro = filtro),
              );
            },
          ),
        ),
        Expanded(
          child: TabBarView(
            children: [
              _lista(
                proximas,
                icono: Icons.event_available,
                titulo: 'Sin citas próximas',
                mensaje: 'Toca "Nueva cita" para agendar una visita.',
              ),
              _lista(
                anteriores,
                icono: Icons.history,
                titulo: 'Sin citas anteriores',
                mensaje: 'Aquí aparecerá el historial de visitas.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _lista(
    List<Cita> citas, {
    required IconData icono,
    required String titulo,
    required String mensaje,
  }) {
    return RefreshIndicator(
      onRefresh: _cargar,
      child: citas.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 40),
                EstadoVacio(icono: icono, titulo: titulo, mensaje: mensaje),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              itemCount: citas.length,
              itemBuilder: (_, i) => CitaCard(
                cita: citas[i],
                onEditar: () => _editar(citas[i]),
                onEliminar: () => _eliminar(citas[i]),
              ),
            ),
    );
  }
}
