import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/mascota.dart';
import '../services/mascota_service.dart';
import '../services/refresh_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_helpers.dart';

class FormularioMascotaScreen extends StatefulWidget {
  final Mascota? mascota;

  const FormularioMascotaScreen({super.key, this.mascota});

  @override
  State<FormularioMascotaScreen> createState() =>
      _FormularioMascotaScreenState();
}

class _FormularioMascotaScreenState extends State<FormularioMascotaScreen> {
  static const _especiesBase = ['Perro', 'Gato', 'Ave', 'Conejo', 'Otro'];
  static const _sexos = ['Macho', 'Hembra'];

  final _formKey = GlobalKey<FormState>();
  final _service = MascotaService();

  late final TextEditingController _nombre;
  late final TextEditingController _raza;
  late final TextEditingController _peso;
  late final TextEditingController _descripcion;

  String? _especie;
  String? _sexo;
  DateTime? _fechaNacimiento;
  bool _errorEspecie = false;
  bool _guardando = false;

  bool get _editando => widget.mascota != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mascota;
    final peso = m?.peso;

    _nombre = TextEditingController(text: m?.nombre ?? '');
    _raza = TextEditingController(text: m?.raza ?? '');
    _peso = TextEditingController(
      text: peso == null ? '' : peso.toStringAsFixed(2),
    );
    _descripcion = TextEditingController(text: m?.descripcion ?? '');
    _especie = m?.especie;
    _sexo = m?.sexo;
    _fechaNacimiento = m?.fechaNacimiento;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _raza.dispose();
    _peso.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final ahora = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaNacimiento ?? ahora,
      firstDate: DateTime(1990),
      lastDate: ahora,
      helpText: 'Fecha de nacimiento',
    );
    if (fecha != null) {
      setState(() => _fechaNacimiento = fecha);
    }
  }

  Future<void> _guardar() async {
    final valido = _formKey.currentState!.validate();
    setState(() => _errorEspecie = _especie == null);
    if (!valido || _especie == null) return;

    final textoPeso = _peso.text.trim().replaceAll(',', '.');
    final mascota = Mascota(
      nombre: _nombre.text.trim(),
      especie: _especie!,
      raza: _raza.text,
      fechaNacimiento: _fechaNacimiento,
      peso: textoPeso.isEmpty ? null : double.parse(textoPeso),
      sexo: _sexo,
      descripcion: _descripcion.text,
    );

    setState(() => _guardando = true);
    try {
      if (_editando) {
        await _service.actualizar(widget.mascota!.id!, mascota);
      } else {
        await _service.crear(mascota);
      }
      Actualizador.notificar();
      if (!mounted) return;
      mostrarMensaje(
        context,
        _editando ? 'Mascota actualizada' : 'Mascota registrada',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarMensaje(context, e.toString(), error: true);
    }
  }

  Widget _etiqueta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.azul,
        ),
      ),
    );
  }

  Widget _chips(
    List<String> opciones,
    String? seleccionado,
    ValueChanged<String> alSeleccionar,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: opciones
          .map(
            (opcion) => ChoiceChip(
              label: Text(opcion),
              selected: opcion == seleccionado,
              selectedColor: AppColors.menta.withAlpha(120),
              onSelected: (_) => alSeleccionar(opcion),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opcionesEspecie = [..._especiesBase];
    if (_especie != null && !opcionesEspecie.contains(_especie)) {
      opcionesEspecie.add(_especie!);
    }

    final fecha = _fechaNacimiento;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar mascota' : 'Registrar mascota'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: AppTheme.campo('Nombre', icono: Icons.badge_outlined),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'El nombre es obligatorio'
                  : null,
            ),
            const SizedBox(height: 20),
            _etiqueta('Especie'),
            _chips(opcionesEspecie, _especie, (valor) {
              setState(() {
                _especie = valor;
                _errorEspecie = false;
              });
            }),
            if (_errorEspecie)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Selecciona una especie',
                  style: TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _raza,
              textCapitalization: TextCapitalization.words,
              decoration: AppTheme.campo(
                'Raza (opcional)',
                icono: Icons.pets_outlined,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _elegirFecha,
              child: InputDecorator(
                decoration:
                    AppTheme.campo(
                      'Fecha de nacimiento',
                      icono: Icons.cake_outlined,
                    ).copyWith(
                      suffixIcon: fecha == null
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () =>
                                  setState(() => _fechaNacimiento = null),
                            ),
                    ),
                child: Text(
                  fecha == null
                      ? 'Seleccionar fecha'
                      : DateFormat("d 'de' MMMM 'de' y", 'es').format(fecha),
                  style: TextStyle(
                    color: fecha == null
                        ? AppColors.textoSuave
                        : AppColors.texto,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _peso,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: AppTheme.campo(
                'Peso en kg (opcional)',
                icono: Icons.monitor_weight_outlined,
              ),
              validator: (v) {
                final texto = (v ?? '').trim().replaceAll(',', '.');
                if (texto.isEmpty) {
                  return null;
                }
                final numero = double.tryParse(texto);
                if (numero == null || numero <= 0) {
                  return 'Ingresa un peso válido';
                }
                if (numero >= 1000) {
                  return 'El peso máximo es 999.99';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _etiqueta('Sexo'),
            _chips(_sexos, _sexo, (valor) => setState(() => _sexo = valor)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descripcion,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: AppTheme.campo(
                'Descripción (opcional)',
                icono: Icons.notes_outlined,
              ),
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
                  : Text(_editando ? 'Guardar cambios' : 'Registrar mascota'),
            ),
          ],
        ),
      ),
    );
  }
}
