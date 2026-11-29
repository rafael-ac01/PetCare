import 'package:flutter/material.dart';

import '../widgets/bottom_navigation.dart';
import 'citas_screen.dart';
import 'home_screen.dart';
import 'mascotas_screen.dart';

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int _indice = 0;

  void _irA(int indice) {
    setState(() => _indice = indice);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: [
          HomeScreen(onVerMascotas: () => _irA(1), onVerCitas: () => _irA(2)),
          const MascotasScreen(),
          const CitasScreen(),
        ],
      ),
      bottomNavigationBar: PetCareBottomNav(indice: _indice, onSeleccion: _irA),
    );
  }
}
