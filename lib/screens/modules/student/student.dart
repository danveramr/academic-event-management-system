import 'package:event_zone/core/colors.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/event_card.dart';
import 'package:flutter/material.dart';

class StudentModule extends StatefulWidget {
  const StudentModule({super.key});

  @override
  State<StudentModule> createState() => _StudentModuleState();
}

class _StudentModuleState extends State<StudentModule> {
  final int _selectedIndex = 1;

  Future<void> _confirmLogout(BuildContext context) async {
    // Cerrar el drawer primero para que el diálogo se muestre limpio en el centro
    Navigator.of(context).pop();
    print("Sesion cerrada");

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // modal: no se cierra tocando fuera
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.logout),
              SizedBox(width: 8),
              Text('Cerrar sesión'),
            ],
          ),
          content: const Text('¿Estás seguro que quieres cerrar la sesión?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      // Aquí pones tu lógica de logout: limpiar tokens, cerrar sesión en backend, etc.
      // Ejemplo: Navigator.pushReplacementNamed(context, '/login');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sesión cerrada.')));
    } else {
      // Canceló
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cancelado')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: ListView(
        children: [
          Center(
            child: Text('¡Próximos Eventos!', style: TextStyle(fontSize: 24)),
          ),
          EventCard(),
          EventCard(),
          EventCard(),
          EventCard(),
        ],
      ),
      drawer: StudentDrawer(),
    );
  }
}
