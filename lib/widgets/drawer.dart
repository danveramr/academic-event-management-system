import 'package:event_zone/l10n/app_localizations.dart';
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
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.logout),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context)!.drawerTitle5),
          ],
        ),
        content: Text(AppLocalizations.of(context)!.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(context)!.confirm),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await SessionService.clear();
      if (!mounted) return;

      // CIERRA drawer + limpia toda la navegación
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil('/landingPage', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Drawer(child: Center(child: CircularProgressIndicator()));
    }
    final l10n = AppLocalizations.of(context);

    if (l10n == null) {
      return const Drawer(child: Center(child: CircularProgressIndicator()));
    }

    return Drawer(
      width: 250,
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.home),
              title: Text(l10n.drawerTitle1),
              onTap: () => Navigator.pushNamed(context, '/studentModule'),
            ),

            // SOLO ORGANIZADOR / ADMIN
            if (rol == 2 || rol == 3)
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(l10n.drawerTitle6),
                onTap: () => Navigator.pushNamed(context, '/createEvents'),
              ),

            ListTile(
              leading: const Icon(Icons.event),
              title: rol == 1
                  ? Text(l10n.drawerTitle2)
                  : Text(l10n.drawerTitle7),
              onTap: () => Navigator.pushNamed(
                context,
                rol == 1 ? '/studentEvents' : '/organizerEvents',
              ),
            ),

            ListTile(
              leading: const Icon(Icons.person),
              title: Text(l10n.drawerTitle3),
              onTap: () => Navigator.pushNamed(context, '/studentProfile'),
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(l10n.drawerTitle4),
              onTap: () => Navigator.pushNamed(context, '/studentConfig'),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.drawerTitle5),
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
