import 'package:event_zone/l10n/app_localizations.dart';
import 'package:event_zone/providers/local_provider.dart';
import 'package:event_zone/providers/theme_provider.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentConfig extends StatelessWidget {
  const StudentConfig({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.drawerTitle4)),
      drawer: Builder(
        builder: (context) {
          return StudentDrawer();
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
            child: Text(AppLocalizations.of(context)!.darkMode),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SwitchListTile(
                title: Text(AppLocalizations.of(context)!.darkMode),
                value: context.watch<ThemeProvider>().isDarkMode,

                onChanged: (v) => context.read<ThemeProvider>().setDarkMode(v),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: Text(AppLocalizations.of(context)!.language),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              value: localeProvider.locale.languageCode,
              items: const [
                DropdownMenuItem(value: 'es', child: Text('Español')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'fr', child: Text('Français')),
              ],
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (lang) {
                if (lang != null) {
                  context.read<LocaleProvider>().setLocale(lang);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
