import 'package:flutter/material.dart';

class StudentDrawer extends StatelessWidget {
  const StudentDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    int rol = 2;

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
        Navigator.pushNamed(context, '/landingPage');
        /*ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Sesión cerrada.')));*/
      } else {
        // Canceló
        /*ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Cancelado')));*/
      }
    }

    return Drawer(
      width: 250,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () => Navigator.pushNamed(context, '/studentModule'),
            ),
            Visibility(
              visible: rol == 2,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Crear evento'),
                    onTap: () => Navigator.pushNamed(
                      context,
                      rol == 1 ? '/studentEvents' : '/organizerEvents',
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('Mis Eventos'),
              onTap: () => Navigator.pushNamed(
                context,
                rol == 1 ? '/studentEvents' : '/organizerEvents',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_2),
              title: const Text('Perfil'),
              onTap: () => Navigator.pushNamed(context, '/studentProfile'),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Configuración'),
              onTap: () => Navigator.pushNamed(context, '/studentConfig'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesión'),
              onTap: () {
                _confirmLogout(context);
              },
            ),
            const Spacer(),
            const Center(child: Text('v1.0')),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
