import 'package:flutter/material.dart';

import '../models/mascota.dart';
import '../services/mascota_service.dart';
import '../services/refresh_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/mascota_card.dart';
import '../widgets/ui_helpers.dart';
import 'detalle_mascota_screen.dart';
import 'formulario_mascota_screen.dart';

class MascotasScreen extends StatefulWidget {
  const MascotasScreen({super.key});

  @override
  State<MascotasScreen> createState() => _MascotasScreenState();
}

class _MascotasScreenState extends State<MascotasScreen> {
  final _service = MascotaService();

  List<Mascota> _mascotas = [];
  bool _cargando = true;
  String? _error;
  String _busqueda = '';
  String _filtroEspecie = 'Todas';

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
      final datos = await _service.obtenerMascotas();
      if (!mounted) return;
      setState(() {
        _mascotas = datos;
        _cargando = false;
        _error = null;
        if (!_especies.contains(_filtroEspecie)) {
          _filtroEspecie = 'Todas';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  List<String> get _especies {
    final lista = _mascotas.map((m) => m.especie).toSet().toList()..sort();
    return ['Todas', ...lista];
  }

  List<Mascota> get _filtradas {
    final texto = _busqueda.trim().toLowerCase();
    return _mascotas.where((m) {
      final coincideEspecie =
          _filtroEspecie == 'Todas' || m.especie == _filtroEspecie;
      final coincideTexto =
          texto.isEmpty ||
          m.nombre.toLowerCase().contains(texto) ||
          (m.raza ?? '').toLowerCase().contains(texto) ||
          m.especie.toLowerCase().contains(texto);
      return coincideEspecie && coincideTexto;
    }).toList();
  }

  void _nueva() {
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
    return Scaffold(
      appBar: AppBar(title: const Text('Mis mascotas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nueva,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: _contenido(),
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return EstadoError(mensaje: _error!, onReintentar: _cargar);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            onChanged: (valor) => setState(() => _busqueda = valor),
            decoration: AppTheme.campo(
              'Buscar por nombre, raza o especie',
              icono: Icons.search,
            ),
          ),
        ),
        if (_especies.length > 2)
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _especies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final especie = _especies[i];
                return ChoiceChip(
                  label: Text(especie),
                  selected: _filtroEspecie == especie,
                  selectedColor: AppColors.menta.withAlpha(120),
                  onSelected: (_) => setState(() => _filtroEspecie = especie),
                );
              },
            ),
          ),
        Expanded(
          child: RefreshIndicator(onRefresh: _cargar, child: _lista()),
        ),
      ],
    );
  }

  Widget _lista() {
    if (_mascotas.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 40),
          EstadoVacio(
            icono: Icons.pets,
            titulo: 'Aún no hay mascotas',
            mensaje: 'Toca "Agregar" para registrar a tu primera mascota.',
          ),
        ],
      );
    }

    final lista = _filtradas;
    if (lista.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 40),
          EstadoVacio(
            icono: Icons.search_off,
            titulo: 'Sin resultados',
            mensaje: 'Prueba con otro nombre o cambia el filtro.',
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      itemCount: lista.length,
      itemBuilder: (_, i) =>
          MascotaCard(mascota: lista[i], onTap: () => _abrir(lista[i])),
    );
  }
}
