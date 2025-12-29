import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class StudentDrawer extends StatefulWidget {
  const StudentDrawer({super.key});

  @override
  State<StudentDrawer> createState() => _StudentDrawerState();
}

class _StudentDrawerState extends State<StudentDrawer> {
  int? rol;
  int? usuarioId;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final token = await SessionService.token;

    if (token == null || JwtDecoder.isExpired(token)) {
      await SessionService.clear();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
      return;
    }

    final decoded = JwtDecoder.decode(token);

    setState(() {
      usuarioId = decoded['usuario_id'];
      rol = decoded['rol'];
      loading = false;
    });
  }

  Future<void> _confirmLogout(BuildContext context) async {
    Navigator.of(context).pop(); // cerrar drawer

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.logout),
            SizedBox(width: 8),
            Text('Cerrar sesión'),
          ],
        ),
        content: const Text('¿Estás seguro que quieres cerrar la sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await SessionService.clear();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/landingPage');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Drawer(child: Center(child: CircularProgressIndicator()));
    }

    return Drawer(
      width: 250,
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () => Navigator.pushNamed(context, '/studentModule'),
            ),

            // SOLO ORGANIZADOR / ADMIN
            if (rol == 2 || rol == 3)
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Crear evento'),
                onTap: () => Navigator.pushNamed(context, '/createEvents'),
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
              leading: const Icon(Icons.person),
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
              onTap: () => _confirmLogout(context),
            ),

            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('v1.0'),
            ),
          ],
        ),
      ),
    );
  }
}
