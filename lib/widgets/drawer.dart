import 'package:flutter/material.dart';

class StudentDrawer extends StatelessWidget {
  const StudentDrawer({super.key});

  @override
  Widget build(BuildContext context) {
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
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('Mis Eventos'),
              onTap: () => Navigator.pushNamed(context, '/studentEvents'),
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
              onTap: () {},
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
