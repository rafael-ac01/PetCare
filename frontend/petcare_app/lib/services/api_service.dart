import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String mensaje;
  ApiException(this.mensaje);

  @override
  String toString() => mensaje;
}

class ApiService {
  // ===========================================================
  //  CAMBIA AQUÍ LA DIRECCIÓN SEGÚN DÓNDE EJECUTES LA APP
  //
  //  Emulador Android ........ '10.0.2.2:8080'
  //  Navegador (Chrome) ...... 'localhost:8080'
  //  Teléfono físico ......... IP de tu PC, ej. '192.168.1.70:8080'
  // ===========================================================
  //static const String host = '10.2.2.0:8080';
  static const String host = 'localhost:8080';

  static String get baseUrl => 'http://$host/api';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };
  static const Duration _tiempoMaximo = Duration(seconds: 10);

  static Future<dynamic> get(String ruta) =>
      _enviar(() => http.get(Uri.parse('$baseUrl$ruta')));

  static Future<dynamic> post(String ruta, Map<String, dynamic> cuerpo) =>
      _enviar(
        () => http.post(
          Uri.parse('$baseUrl$ruta'),
          headers: _headers,
          body: jsonEncode(cuerpo),
        ),
      );

  static Future<dynamic> put(String ruta, Map<String, dynamic> cuerpo) =>
      _enviar(
        () => http.put(
          Uri.parse('$baseUrl$ruta'),
          headers: _headers,
          body: jsonEncode(cuerpo),
        ),
      );

  static Future<dynamic> delete(String ruta) =>
      _enviar(() => http.delete(Uri.parse('$baseUrl$ruta')));

  static Future<dynamic> _enviar(
    Future<http.Response> Function() peticion,
  ) async {
    try {
      final respuesta = await peticion().timeout(_tiempoMaximo);
      final texto = utf8.decode(respuesta.bodyBytes);

      if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
        return texto.isEmpty ? null : jsonDecode(texto);
      }

      String mensaje = 'Error del servidor (${respuesta.statusCode})';
      try {
        final datos = jsonDecode(texto);
        if (datos is Map && datos['error'] != null) {
          mensaje = datos['error'].toString();
        }
      } catch (_) {}
      throw ApiException(mensaje);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('El servidor tardó demasiado en responder.');
    } catch (_) {
      throw ApiException(
        'No se pudo conectar con el servidor. Verifica que la API esté '
        'encendida y que la dirección en api_service.dart sea correcta.',
      );
    }
  }
}
