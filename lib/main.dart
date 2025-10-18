import 'package:event_zone/screens/login_screen.dart';
import 'package:event_zone/screens/onboarding_page_screen.dart';
import 'package:event_zone/screens/landing_page_screen.dart';
import 'package:event_zone/screens/sign_up_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const App());

//const backgroundImage = 'assets/fullscreen.jpg';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
    );

    return MaterialApp(
      title: 'Introduction screen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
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
      },
      home: const OnBoardingPage(),
    );
  }
}
