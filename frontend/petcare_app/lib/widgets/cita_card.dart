import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/cita.dart';
import '../theme/app_theme.dart';

class CitaCard extends StatelessWidget {
  final Cita cita;
  final bool mostrarMascota;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;

  const CitaCard({
    super.key,
    required this.cita,
    this.mostrarMascota = true,
    this.onEditar,
    this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.colorEstado(cita.estado);
    final tieneMenu = onEditar != null || onEliminar != null;
    final mascota = cita.mascota;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.decoracionTarjeta,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: color.withAlpha(35),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('d', 'es').format(cita.fechaHora),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  DateFormat('MMM', 'es').format(cita.fechaHora).toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cita.motivo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.azul,
                  ),
                ),
                if (mostrarMascota && mascota != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${mascota.emoji} ${mascota.nombre}',
                    style: const TextStyle(color: AppColors.texto),
                  ),
                ],
                const SizedBox(height: 4),
                _linea(Icons.medical_services_outlined, cita.veterinario),
                const SizedBox(height: 2),
                _linea(
                  Icons.schedule,
                  DateFormat(
                    'EEE d MMM y · HH:mm',
                    'es',
                  ).format(cita.fechaHora),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withAlpha(35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cita.estado,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (tieneMenu)
            PopupMenuButton<String>(
              onSelected: (valor) {
                if (valor == 'editar') {
                  onEditar?.call();
                } else {
                  onEliminar?.call();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
              ],
            ),
        ],
      ),
    );
  }

  Widget _linea(IconData icono, String texto) {
    return Row(
      children: [
        Icon(icono, size: 15, color: AppColors.textoSuave),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textoSuave, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
