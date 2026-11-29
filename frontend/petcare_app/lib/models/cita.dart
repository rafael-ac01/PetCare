import 'package:intl/intl.dart';

import 'mascota.dart';

class Cita {
  final int? id;
  final int mascotaId;
  final Mascota? mascota;
  final String veterinario;
  final DateTime fechaHora;
  final String motivo;
  final String estado;

  const Cita({
    this.id,
    required this.mascotaId,
    this.mascota,
    required this.veterinario,
    required this.fechaHora,
    required this.motivo,
    this.estado = 'Pendiente',
  });

  factory Cita.fromJson(Map<String, dynamic> json) {
    final datosMascota = json['mascota'];
    final mascota = datosMascota is Map<String, dynamic>
        ? Mascota.fromJson(datosMascota)
        : null;

    return Cita(
      id: (json['id'] as num?)?.toInt(),
      mascotaId: mascota?.id ?? 0,
      mascota: mascota,
      veterinario: json['veterinario'] as String? ?? '',
      fechaHora: parsearFecha(json['fechaHora']) ?? DateTime.now(),
      motivo: json['motivo'] as String? ?? '',
      estado: json['estado'] as String? ?? 'Pendiente',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mascota': {'id': mascotaId},
      'veterinario': veterinario.trim(),
      'fechaHora': DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(fechaHora),
      'motivo': motivo.trim(),
      'estado': estado,
    };
  }

  bool get esProxima =>
      estado == 'Pendiente' && !fechaHora.isBefore(DateTime.now());
}
