import 'package:intl/intl.dart';

DateTime? parsearFecha(dynamic valor) {
  if (valor == null) return null;
  if (valor is String) return DateTime.parse(valor);
  if (valor is List) {
    final n = valor.map((e) => (e as num).toInt()).toList();
    return DateTime(
      n[0],
      n[1],
      n[2],
      n.length > 3 ? n[3] : 0,
      n.length > 4 ? n[4] : 0,
    );
  }
  return null;
}

class Mascota {
  final int? id;
  final String nombre;
  final String especie;
  final String? raza;
  final DateTime? fechaNacimiento;
  final double? peso;
  final String? sexo;
  final String? descripcion;

  const Mascota({
    this.id,
    required this.nombre,
    required this.especie,
    this.raza,
    this.fechaNacimiento,
    this.peso,
    this.sexo,
    this.descripcion,
  });

  factory Mascota.fromJson(Map<String, dynamic> json) {
    return Mascota(
      id: (json['id'] as num?)?.toInt(),
      nombre: json['nombre'] as String? ?? '',
      especie: json['especie'] as String? ?? '',
      raza: json['raza'] as String?,
      fechaNacimiento: parsearFecha(json['fechaNacimiento']),
      peso: (json['peso'] as num?)?.toDouble(),
      sexo: json['sexo'] as String?,
      descripcion: json['descripcion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final nacimiento = fechaNacimiento;
    return {
      'nombre': nombre,
      'especie': especie,
      'raza': (raza == null || raza!.trim().isEmpty) ? null : raza!.trim(),
      'fechaNacimiento': nacimiento == null
          ? null
          : DateFormat('yyyy-MM-dd').format(nacimiento),
      'peso': peso,
      'sexo': sexo,
      'descripcion': (descripcion == null || descripcion!.trim().isEmpty)
          ? null
          : descripcion!.trim(),
    };
  }

  String get emoji {
    switch (especie.toLowerCase()) {
      case 'perro':
        return '🐶';
      case 'gato':
        return '🐱';
      case 'ave':
        return '🐦';
      case 'conejo':
        return '🐰';
      default:
        return '🐾';
    }
  }

  String get especieYRaza {
    final r = raza;
    return (r == null || r.trim().isEmpty) ? especie : '$especie · $r';
  }

  String get edad {
    final nacimiento = fechaNacimiento;
    if (nacimiento == null) return 'Edad desconocida';

    final hoy = DateTime.now();
    int meses =
        (hoy.year - nacimiento.year) * 12 + hoy.month - nacimiento.month;
    if (hoy.day < nacimiento.day) meses--;
    if (meses < 0) meses = 0;

    if (meses < 1) return 'Recién nacido';
    if (meses < 12) return '$meses ${meses == 1 ? 'mes' : 'meses'}';

    final anios = meses ~/ 12;
    final resto = meses % 12;
    final textoAnios = '$anios ${anios == 1 ? 'año' : 'años'}';
    return resto == 0
        ? textoAnios
        : '$textoAnios y $resto ${resto == 1 ? 'mes' : 'meses'}';
  }

  String get pesoTexto =>
      peso == null ? 'Sin dato' : '${peso!.toStringAsFixed(2)} kg';
}
