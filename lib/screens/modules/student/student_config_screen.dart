import 'package:event_zone/providers/theme_provider.dart';
import 'package:event_zone/screens/settings_screen.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentConfig extends StatefulWidget {
  const StudentConfig({super.key});

  @override
  State<StudentConfig> createState() => _StudentConfigState();
}

class _StudentConfigState extends State<StudentConfig> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            themeMode: themeProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            home: const SettingsView(),
          );
        },
      ),
    );
  }
}
