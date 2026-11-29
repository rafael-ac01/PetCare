import 'package:flutter/foundation.dart';

/// Aviso global: cuando se crea, edita o elimina algo, las pantallas
/// que escuchan esta versión vuelven a consultar la API.
class Actualizador {
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static void notificar() {
    version.value++;
  }
}
