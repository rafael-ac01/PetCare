import 'package:flutter/material.dart';

class PetCareBottomNav extends StatelessWidget {
  final int indice;
  final ValueChanged<int> onSeleccion;

  const PetCareBottomNav({
    super.key,
    required this.indice,
    required this.onSeleccion,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: indice,
      onDestinationSelected: onSeleccion,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.pets_outlined),
          selectedIcon: Icon(Icons.pets),
          label: 'Mascotas',
        ),
        NavigationDestination(
          icon: Icon(Icons.event_note_outlined),
          selectedIcon: Icon(Icons.event_note),
          label: 'Citas',
        ),
      ],
    );
  }
}
