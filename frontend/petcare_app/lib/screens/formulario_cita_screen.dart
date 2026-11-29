import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/cita.dart';
import '../models/mascota.dart';
import '../services/cita_service.dart';
import '../services/mascota_service.dart';
import '../services/refresh_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_helpers.dart';

class FormularioCitaScreen extends StatefulWidget {
  final Cita? cita;
  final Mascota? mascotaInicial;

  const FormularioCitaScreen({super.key, this.cita, this.mascotaInicial});

  @override
  State<FormularioCitaScreen> createState() => _FormularioCitaScreenState();
}

class _FormularioCitaScreenState extends State<FormularioCitaScreen> {
  static const _estados = ['Pendiente', 'Completada', 'Cancelada'];

  final _formKey = GlobalKey<FormState>();
  final _citaService = CitaService();
  final _mascotaService = MascotaService();

  late final TextEditingController _veterinario;
  late final TextEditingController _motivo;

  List<Mascota> _mascotas = [];
  bool _cargando = true;
  String? _errorCarga;

  int? _mascotaId;
  DateTime? _fecha;
  TimeOfDay? _hora;
  String _estado = 'Pendiente';
  bool _guardando = false;

  bool get _editando => widget.cita != null;

  @override
  void initState() {
    super.initState();
    final c = widget.cita;

    _veterinario = TextEditingController(text: c?.veterinario ?? '');
    _motivo = TextEditingController(text: c?.motivo ?? '');
    _mascotaId = c?.mascotaId ?? widget.mascotaInicial?.id;

    if (c != null) {
      _fecha = DateTime(c.fechaHora.year, c.fechaHora.month, c.fechaHora.day);
      _hora = TimeOfDay(hour: c.fechaHora.hour, minute: c.fechaHora.minute);
      _estado = c.estado;
    }

    _cargarMascotas();
  }

  @override
  void dispose() {
    _veterinario.dispose();
    _motivo.dispose();
    super.dispose();
  }

  Future<void> _cargarMascotas() async {
    setState(() {
      _cargando = true;
      _errorCarga = null;
    });
    try {
      final datos = await _mascotaService.obtenerMascotas();
      if (!mounted) return;
      setState(() {
        _mascotas = datos;
        _cargando = false;
        if (!datos.any((m) => m.id == _mascotaId)) {
          _mascotaId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCarga = e.toString();
        _cargando = false;
      });
    }
  }

  Future<void> _elegirFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Fecha de la cita',
    );
    if (fecha != null) {
      setState(() => _fecha = fecha);
    }
  }

  Future<void> _elegirHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: _hora ?? TimeOfDay.now(),
      helpText: 'Hora de la cita',
    );
    if (hora != null) {
      setState(() => _hora = hora);
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final fecha = _fecha;
    final hora = _hora;
    if (fecha == null || hora == null) {
      mostrarMensaje(
        context,
        'Selecciona la fecha y la hora de la cita',
        error: true,
      );
      return;
    }

    final cita = Cita(
      mascotaId: _mascotaId!,
      veterinario: _veterinario.text,
      fechaHora: DateTime(
        fecha.year,
        fecha.month,
        fecha.day,
        hora.hour,
        hora.minute,
      ),
      motivo: _motivo.text,
      estado: _estado,
    );

    setState(() => _guardando = true);
    try {
      if (_editando) {
        await _citaService.actualizar(widget.cita!.id!, cita);
      } else {
        await _citaService.crear(cita);
      }
      Actualizador.notificar();
      if (!mounted) return;
      mostrarMensaje(
        context,
        _editando ? 'Cita actualizada' : 'Cita registrada',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarMensaje(context, e.toString(), error: true);
    }
  }

  Widget _selector({
    required String etiqueta,
    required IconData icono,
    required String texto,
    required bool vacio,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: AppTheme.campo(etiqueta, icono: icono),
        child: Text(
          texto,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: vacio ? AppColors.textoSuave : AppColors.texto,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar cita' : 'Registrar cita')),
      body: _contenido(),
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorCarga != null) {
      return EstadoError(mensaje: _errorCarga!, onReintentar: _cargarMascotas);
    }
    if (_mascotas.isEmpty) {
      return const EstadoVacio(
        icono: Icons.pets,
        titulo: 'Primero registra una mascota',
        mensaje: 'Necesitas al menos una mascota para agendar una cita.',
      );
    }

    final fecha = _fecha;
    final hora = _hora;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          DropdownButtonFormField<int>(
            initialValue: _mascotaId,
            decoration: AppTheme.campo('Mascota', icono: Icons.pets_outlined),
            items: _mascotas
                .map(
                  (m) => DropdownMenuItem<int>(
                    value: m.id,
                    child: Text('${m.emoji} ${m.nombre}'),
                  ),
                )
                .toList(),
            onChanged: (valor) => setState(() => _mascotaId = valor),
            validator: (valor) =>
                valor == null ? 'Selecciona una mascota' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _veterinario,
            textCapitalization: TextCapitalization.words,
            decoration: AppTheme.campo(
              'Veterinario',
              icono: Icons.medical_services_outlined,
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'El nombre del veterinario es obligatorio'
                : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _selector(
                  etiqueta: 'Fecha',
                  icono: Icons.calendar_month_outlined,
                  texto: fecha == null
                      ? 'Elegir'
                      : DateFormat('d MMM y', 'es').format(fecha),
                  vacio: fecha == null,
                  onTap: _elegirFecha,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _selector(
                  etiqueta: 'Hora',
                  icono: Icons.schedule,
                  texto: hora == null ? 'Elegir' : hora.format(context),
                  vacio: hora == null,
                  onTap: _elegirHora,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _motivo,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppTheme.campo(
              'Motivo de la consulta',
              icono: Icons.edit_note_outlined,
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'El motivo es obligatorio'
                : null,
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Estado de la cita',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.azul,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            children: _estados
                .map(
                  (estado) => ChoiceChip(
                    label: Text(estado),
                    selected: estado == _estado,
                    selectedColor: AppColors.colorEstado(estado).withAlpha(70),
                    onSelected: (_) => setState(() => _estado = estado),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _guardando ? null : _guardar,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: _guardando
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(_editando ? 'Guardar cambios' : 'Registrar cita'),
          ),
        ],
      ),
    );
  }
}
