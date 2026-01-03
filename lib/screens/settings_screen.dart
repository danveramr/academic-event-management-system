import 'package:event_zone/l10n/app_localizations.dart';
import 'package:event_zone/preferences/preferences_keys.dart';
import 'package:event_zone/providers/theme_provider.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _darkMode = false;
  String _language = 'es';
  double _fontZise = 16;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  _savePreferences(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    }
  }

  _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool(PreferencesKeys.darkMode) ?? false;
      _language = prefs.getString(PreferencesKeys.language) ?? 'es';
      _fontZise = prefs.getDouble(PreferencesKeys.fontSize) ?? 16.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: Column(
        children: [
          SwitchListTile(
            title: Text('Modo obscuro'),
            value: _darkMode,
            onChanged: (darkMode) {
              setState(() {
                _darkMode = darkMode;
                Provider.of<ThemeProvider>(
                  context,
                  listen: false,
                ).setDarkMode(darkMode);
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField(
              value: _language,
              items: [
                DropdownMenuItem(value: 'es', child: Text('Español')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'fr', child: Text('Français')),
              ],
              onChanged: (language) {
                if (language != null) {
                  setState(() {
                    _language = language;
                    _savePreferences(PreferencesKeys.language, language);
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'Idioma',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              'Texto ajustable en tamaño',
              style: TextStyle(fontSize: _fontZise),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Text('Tamaño de la fuente: ${_fontZise.toStringAsFixed(0)}'),
          ),
          Slider(
            min: 14,
            max: 24,
            value: _fontZise,
            onChanged: (fontSize) {
              setState(() {
                _fontZise = fontSize;
                _savePreferences(PreferencesKeys.fontSize, fontSize);
              });
            },
            divisions: 10,
          ),
        ],
      ),
      drawer: Builder(
        builder: (context) {
          return StudentDrawer();
        },
      ),
    );
  }
}
