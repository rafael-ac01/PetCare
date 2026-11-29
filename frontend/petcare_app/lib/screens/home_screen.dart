import 'package:flutter/material.dart';

import '../models/cita.dart';
import '../models/mascota.dart';
import '../services/cita_service.dart';
import '../services/mascota_service.dart';
import '../services/refresh_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/cita_card.dart';
import '../widgets/ui_helpers.dart';
import 'detalle_mascota_screen.dart';
import 'formulario_mascota_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onVerMascotas;
  final VoidCallback onVerCitas;

  const HomeScreen({
    super.key,
    required this.onVerMascotas,
    required this.onVerCitas,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _mascotaService = MascotaService();
  final _citaService = CitaService();

  List<Mascota> _mascotas = [];
  List<Cita> _citas = [];
  bool _cargando = true;
  String? _error;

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
      final resultado = await Future.wait([
        _mascotaService.obtenerMascotas(),
        _citaService.obtenerCitas(),
      ]);
      if (!mounted) return;
      setState(() {
        _mascotas = resultado[0] as List<Mascota>;
        _citas = resultado[1] as List<Cita>;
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

  List<Cita> get _proximas {
    final lista = _citas.where((c) => c.esProxima).toList();
    lista.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    return lista;
  }

  void _registrar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormularioMascotaScreen()),
    );
  }

  void _abrir(Mascota mascota) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalleMascotaScreen(mascota: mascota)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: _contenido()));
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return EstadoError(mensaje: _error!, onReintentar: _cargar);
    }

    final proximas = _proximas;

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _encabezado(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _estadistica(
                  icono: Icons.pets,
                  valor: '${_mascotas.length}',
                  etiqueta: _mascotas.length == 1 ? 'Mascota' : 'Mascotas',
                  color: AppColors.menta,
                  onTap: widget.onVerMascotas,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _estadistica(
                  icono: Icons.event_available,
                  valor: '${proximas.length}',
                  etiqueta: proximas.length == 1
                      ? 'Cita próxima'
                      : 'Citas próximas',
                  color: const Color(0xFFE0A24A),
                  onTap: widget.onVerCitas,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _titulo('Próximas citas', widget.onVerCitas),
          const SizedBox(height: 12),
          if (proximas.isEmpty)
            const EstadoVacio(
              icono: Icons.event_busy,
              titulo: 'No tienes citas próximas',
              mensaje: 'Agenda una desde el perfil de tu mascota o en la pestaña Citas.',
            )
          else
            ...proximas.take(3).map((cita) => CitaCard(cita: cita)),
          const SizedBox(height: 12),
          _titulo('Mis mascotas', widget.onVerMascotas),
          const SizedBox(height: 12),
          if (_mascotas.isEmpty)
            const EstadoVacio(
              icono: Icons.pets,
              titulo: 'Aún no hay mascotas',
              mensaje: 'Registra a tu primera mascota para comenzar.',
            )
          else
            SizedBox(
              height: 124,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _mascotas.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _tarjetaMascota(_mascotas[i]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _encabezado() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.azul, Color(0xFF3A6F8F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¡Hola! 👋',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bienvenido a PetCare',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Administra a tus mascotas y sus citas veterinarias en un solo lugar.',
            style: TextStyle(color: Colors.white70, height: 1.3),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _registrar,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.menta,
              foregroundColor: AppColors.azul,
            ),
            icon: const Icon(Icons.add),
            label: const Text('Registrar mascota'),
          ),
        ],
      ),
    );
  }

  Widget _estadistica({
    required IconData icono,
    required String valor,
    required String etiqueta,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: AppTheme.decoracionTarjeta,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withAlpha(40),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icono, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        valor,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.azul,
                        ),
                      ),
                      Text(
                        etiqueta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _titulo(String texto, VoidCallback onVerTodas) {
    return Row(
      children: [
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.azul,
            ),
          ),
        ),
        TextButton(onPressed: onVerTodas, child: const Text('Ver todas')),
      ],
    );
  }

  Widget _tarjetaMascota(Mascota mascota) {
    return Container(
      width: 104,
      decoration: AppTheme.decoracionTarjeta,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _abrir(mascota),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.menta.withAlpha(60),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    mascota.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mascota.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.azul,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
