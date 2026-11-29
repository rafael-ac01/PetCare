import '../models/cita.dart';
import 'api_service.dart';

class CitaService {
  Future<List<Cita>> obtenerCitas() async {
    final datos = await ApiService.get('/citas') as List<dynamic>;
    return datos.map((e) => Cita.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Cita>> obtenerCitasPorMascota(int mascotaId) async {
    final datos =
        await ApiService.get('/citas/mascota/$mascotaId') as List<dynamic>;
    return datos.map((e) => Cita.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Cita> crear(Cita cita) async {
    final datos = await ApiService.post('/citas', cita.toJson());
    return Cita.fromJson(datos as Map<String, dynamic>);
  }

  Future<Cita> actualizar(int id, Cita cita) async {
    final datos = await ApiService.put('/citas/$id', cita.toJson());
    return Cita.fromJson(datos as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await ApiService.delete('/citas/$id');
  }
}
