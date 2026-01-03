import 'package:event_zone/providers/local_provider.dart';
import 'package:event_zone/providers/theme_provider.dart';
import 'package:event_zone/screens/QR_scanner_screen.dart';
import 'package:event_zone/screens/forgotten_password/forgotten_password_email.dart';
import 'package:event_zone/screens/login/recover_account.dart';
import 'package:event_zone/screens/modules/admin.dart';
import 'package:event_zone/screens/organizer/create_events.dart';
import 'package:event_zone/screens/organizer/organizer.dart';
import 'package:event_zone/screens/modules/student/student.dart';
import 'package:event_zone/screens/login/login_screen.dart';
import 'package:event_zone/screens/modules/student/student_config_screen.dart';
import 'package:event_zone/screens/modules/student/student_events_screen.dart';
import 'package:event_zone/screens/modules/student/student_notifications_screen.dart';
import 'package:event_zone/screens/modules/student/student_profile_screen.dart';
import 'package:event_zone/screens/onboarding_page_screen.dart';
import 'package:event_zone/screens/landing_page_screen.dart';
import 'package:event_zone/screens/sign_up/credentials_screen.dart';
import 'package:event_zone/screens/sign_up/token_screen.dart';
import 'package:event_zone/screens/sign_up/user_data_screen.dart';
import 'package:flutter/material.dart';
// removed unused imports: settings_screen, services, flutter_localizations
import 'package:event_zone/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const App(),
    ),
  );
}

//const backgroundImage = 'assets/fullscreen.jpg';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return MaterialApp(
      locale: localeProvider.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),

      darkTheme: ThemeData.dark(),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const OnBoardingPage(),
      routes: {
        '/landingPage': (context) => const LandingPageScreen(),
        '/onBoardingPage': (context) => const OnBoardingPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/login') {
          //final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (context) => LoginScreen());
        }
        if (settings.name == '/signUp') {
          //final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (context) => SignUpScreen());
        }

        if (settings.name == '/forgottenPassword') {
          //final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (context) => ForgottenPassword());
        }

        if (settings.name == '/organizerModule') {
          //final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (context) => OrganizerEvents());
        }
        if (settings.name == '/adminModule') {
          //final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (context) => AdminModule());
        }
        if (settings.name == '/token') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => TokenScreen(
              email: args['email'],
              contrasena: args['contrasena'],
              tipo: args['tipo'],
            ),
          );
        }

        if (settings.name == '/recoverAccount') {
          final args = settings.arguments as Map<String, dynamic>;

          return MaterialPageRoute(
            builder: (context) =>
                RecoverAccount(resetToken: args['resetToken']),
          );
        }
        if (settings.name == '/userInfo') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => UserDataScreen(
              email: args['email'],
              contrasena: args['contrasena'],
            ),
          );
        }

        //Rutas StudentModule

        if (settings.name == '/studentModule') {
          //final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (context) => StudentModule());
        }

        if (settings.name == '/studentEvents') {
          return MaterialPageRoute(builder: (context) => StudentEvents());
        }

        if (settings.name == '/organizerEvents') {
          return MaterialPageRoute(builder: (context) => OrganizerEvents());
        }

        if (settings.name == '/createEvents') {
          return MaterialPageRoute(builder: (context) => CreateEvents());
        }

        if (settings.name == '/studentProfile') {
          return MaterialPageRoute(builder: (context) => StudentProfile());
        }

        if (settings.name == '/studentConfig') {
          return MaterialPageRoute(builder: (context) => StudentConfig());
        }

        if (settings.name == '/studentNotifications') {
          return MaterialPageRoute(
            builder: (context) => StudentNotifications(),
          );
        }

        if (settings.name == '/QR_scanner') {
          return MaterialPageRoute(builder: (context) => QRScannerView());
        }

        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text("Ruta no encontrada: ${settings.name}")),
          ),
        );
      },
    );
  }
}
