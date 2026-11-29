import '../models/mascota.dart';
import 'api_service.dart';

class MascotaService {
  Future<List<Mascota>> obtenerMascotas() async {
    final datos = await ApiService.get('/mascotas') as List<dynamic>;
    return datos
        .map((e) => Mascota.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Mascota> obtenerMascota(int id) async {
    final datos = await ApiService.get('/mascotas/$id');
    return Mascota.fromJson(datos as Map<String, dynamic>);
  }

  Future<Mascota> crear(Mascota mascota) async {
    final datos = await ApiService.post('/mascotas', mascota.toJson());
    return Mascota.fromJson(datos as Map<String, dynamic>);
  }

  Future<Mascota> actualizar(int id, Mascota mascota) async {
    final datos = await ApiService.put('/mascotas/$id', mascota.toJson());
    return Mascota.fromJson(datos as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await ApiService.delete('/mascotas/$id');
  }
}
