import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';

class LandingPageScreen extends StatefulWidget {
  const LandingPageScreen({super.key});

  @override
  State<LandingPageScreen> createState() => _LandingPageScreenState();
}

class _LandingPageScreenState extends State<LandingPageScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 230, 255, 255),
      body: SafeArea(
        child: SizedBox(
          height: double.infinity,
          child: Column(
            children: [
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 150,
                child: Image.asset('assets/images/EscudoESCOM.png'),
              ),
              SizedBox(
                width: double.infinity,
                height: 300,
                child: Image.asset('assets/images/Logo2.png'),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /*Column(
                    children: [Text('EventZone', style: TextStyle(fontSize: 40))],
                  ),*/
                  SizedBox(height: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/login');
                          },
                          style: ButtonStyle(
                            shape:
                                WidgetStateProperty.all<RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      5,
                                    ), // o el radio que quieras
                                  ),
                                ),
                            backgroundColor: WidgetStateProperty.all(
                              AppColors.button,
                            ),
                          ),
                          child: Text(
                            'Iniciar sesión',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      SizedBox(
                        width: 150,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/signUp');
                          },
                          style: ButtonStyle(
                            shape:
                                WidgetStateProperty.all<RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      5,
                                    ), // o el radio que quieras
                                  ),
                                ),
                            backgroundColor: WidgetStateProperty.all(
                              AppColors.button,
                            ),
                          ),
                          child: Text(
                            'Regístrate',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Spacer(),
              Text('Powered by ESCOM'),
            ],
          ),
        ),
      ),
    );
  }
}
