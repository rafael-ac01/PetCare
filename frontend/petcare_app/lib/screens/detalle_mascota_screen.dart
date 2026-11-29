import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/cita.dart';
import '../models/mascota.dart';
import '../services/cita_service.dart';
import '../services/mascota_service.dart';
import '../services/refresh_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/cita_card.dart';
import '../widgets/ui_helpers.dart';
import 'formulario_cita_screen.dart';
import 'formulario_mascota_screen.dart';

class DetalleMascotaScreen extends StatefulWidget {
  final Mascota mascota;

  const DetalleMascotaScreen({super.key, required this.mascota});

  @override
  State<DetalleMascotaScreen> createState() => _DetalleMascotaScreenState();
}

class _DetalleMascotaScreenState extends State<DetalleMascotaScreen> {
  final _mascotaService = MascotaService();
  final _citaService = CitaService();

  late Mascota _mascota;
  List<Cita> _citas = [];
  bool _cargando = true;
  String? _error;
  bool _eliminada = false;

  @override
  void initState() {
    super.initState();
    _mascota = widget.mascota;
    Actualizador.version.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    Actualizador.version.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    if (_eliminada) return;
    final id = widget.mascota.id!;
    try {
      final resultado = await Future.wait([
        _mascotaService.obtenerMascota(id),
        _citaService.obtenerCitasPorMascota(id),
      ]);
      if (!mounted || _eliminada) return;
      setState(() {
        _mascota = resultado[0] as Mascota;
        _citas = resultado[1] as List<Cita>;
        _cargando = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || _eliminada) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  void _editar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioMascotaScreen(mascota: _mascota),
      ),
    );
  }

  Future<void> _eliminar() async {
    final confirmado = await confirmar(
      context,
      titulo: '¿Eliminar a ${_mascota.nombre}?',
      mensaje: 'También se eliminarán todas sus citas. Esta acción no se puede deshacer.',
    );
    if (!confirmado || !mounted) return;

    try {
      await _mascotaService.eliminar(_mascota.id!);
      _eliminada = true;
      Actualizador.notificar();
      if (!mounted) return;
      mostrarMensaje(context, 'Mascota eliminada');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje(context, e.toString(), error: true);
    }
  }

  void _nuevaCita() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioCitaScreen(mascotaInicial: _mascota),
      ),
    );
  }

  void _editarCita(Cita cita) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormularioCitaScreen(cita: cita)),
    );
  }

  Future<void> _eliminarCita(Cita cita) async {
    final confirmado = await confirmar(
      context,
      titulo: '¿Eliminar esta cita?',
      mensaje: 'Se eliminará la cita "${cita.motivo}".',
    );
    if (!confirmado || !mounted) return;

    try {
      await _citaService.eliminar(cita.id!);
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
    return Scaffold(
      appBar: AppBar(title: Text(_mascota.nombre)),
      body: RefreshIndicator(
        onRefresh: _cargar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _encabezado(),
            const SizedBox(height: 12),
            _informacion(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _editar,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _eliminar,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Eliminar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Historial de citas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.azul,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _nuevaCita,
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva cita'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _historial(),
          ],
        ),
      ),
    );
  }

  Widget _encabezado() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.decoracionTarjeta,
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.menta.withAlpha(60),
              shape: BoxShape.circle,
            ),
            child: Text(_mascota.emoji, style: const TextStyle(fontSize: 46)),
          ),
          const SizedBox(height: 12),
          Text(
            _mascota.nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.azul,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _mascota.especieYRaza,
            style: const TextStyle(color: AppColors.textoSuave, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _informacion() {
    final nacimiento = _mascota.fechaNacimiento;
    final descripcion = _mascota.descripcion;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: AppTheme.decoracionTarjeta,
      child: Column(
        children: [
          _dato(Icons.cake_outlined, 'Edad', _mascota.edad),
          if (nacimiento != null)
            _dato(
              Icons.event_outlined,
              'Nacimiento',
              DateFormat("d 'de' MMMM 'de' y", 'es').format(nacimiento),
            ),
          _dato(Icons.transgender, 'Sexo', _mascota.sexo ?? 'Sin dato'),
          _dato(Icons.monitor_weight_outlined, 'Peso', _mascota.pesoTexto),
          if (descripcion != null && descripcion.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  descripcion,
                  style: const TextStyle(color: AppColors.texto, height: 1.4),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dato(IconData icono, String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, size: 20, color: AppColors.menta),
          const SizedBox(width: 12),
          Text(etiqueta, style: const TextStyle(color: AppColors.textoSuave)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.texto,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historial() {
    if (_cargando) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return EstadoError(mensaje: _error!, onReintentar: _cargar);
    }
    if (_citas.isEmpty) {
      return const EstadoVacio(
        icono: Icons.event_busy,
        titulo: 'Sin citas registradas',
        mensaje: 'Toca "Nueva cita" para agendar la primera visita.',
      );
    }

    return Column(
      children: _citas
          .map(
            (cita) => CitaCard(
              cita: cita,
              mostrarMascota: false,
              onEditar: () => _editarCita(cita),
              onEliminar: () => _eliminarCita(cita),
            ),
          )
          .toList(),
    );
  }
}
