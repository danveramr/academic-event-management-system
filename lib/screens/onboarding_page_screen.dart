import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/landing_page_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';

class OnBoardingPage extends StatefulWidget {
  const OnBoardingPage({super.key});

  @override
  OnBoardingPageState createState() => OnBoardingPageState();
}

class OnBoardingPageState extends State<OnBoardingPage> {
  final introKey = GlobalKey<IntroductionScreenState>();

  void _onIntroEnd(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LandingPageScreen()),
    );
  }

  Widget _buildImage(String assetName, [double width = 350]) {
    return Image.asset('assets/images/$assetName', width: width);
  }

  @override
  Widget build(BuildContext context) {
    const bodyStyle = TextStyle(fontSize: 19.0);

    const pageDecoration = PageDecoration(
      titleTextStyle: TextStyle(fontSize: 28.0, fontWeight: FontWeight.w700),
      bodyTextStyle: bodyStyle,
      bodyPadding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      pageColor: AppColors.primary,
      imagePadding: EdgeInsets.zero,
    );

    return IntroductionScreen(
      key: introKey,
      globalBackgroundColor: AppColors.primary,
      allowImplicitScrolling: true,
      autoScrollDuration: 5000,
      infiniteAutoScroll: false,
      showSkipButton: false,
      showNextButton: false,
      /*globalHeader: Align(
        alignment: Alignment.topRight,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, right: 16),
            child: _buildImage('Eventos_1.webp', 100),
          ),
        ),
      ),*/
      pages: [
        PageViewModel(
          title: "¡Bienvenido!",
          body:
              "Tu herramienta para descubrir, gestionar y participar en todos los eventos de tu universidad.",
          image: _buildImage('Logo.png', 250),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Explora Eventos",
          body:
              "Descubre todos los eventos académicos, culturales y deportivos del instituto. Nunca te perderás de nada.",
          image: _buildImage('Eventos_1.webp'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Registrate y participa",
          body:
              "Como alumno podrás regístrarte en tus eventos favoritos y gestiona tu participación de forma rápida y segura.",
          image: _buildImage('Eventos_3.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Promueve tus eventos",
          body:
              "Crea tu cuenta de organizador y podrás crear y compartir tus eventos con la comunidad universitaria de manera sencilla.",
          image: _buildImage('Eventos_4.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "¡Comienza ahora!",
          body: "¡Explora, participa y organiza! Comienza ahora con EventZone.",
          //image: _buildImage('img2.jpg'),
          footer: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/landingPage');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: const Text('Iniciar', style: TextStyle(color: Colors.white)),
          ),
          image: _buildImage('Eventos_5.jpeg'),
          decoration: pageDecoration.copyWith(
            bodyFlex: 6,
            imageFlex: 6,
            safeArea: 80,
          ),
        ),
      ],
      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context), // You can override onSkip callback
      skipOrBackFlex: 0,
      nextFlex: 0,
      showBackButton: false,
      //rtl: true, // Display as right-to-left
      back: const Icon(
        Icons.arrow_back,
        color: Color.fromARGB(255, 75, 175, 224),
      ),
      skip: const Text('Skip', style: TextStyle(fontWeight: FontWeight.w600)),
      //next: const Icon(Icons.arrow_forward),
      /*done: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Color.fromARGB(255, 75, 175, 224),
        ),

        child: const Text(
          'Done',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),*/
      showDoneButton: false,
      curve: Curves.fastLinearToSlowEaseIn,
      controlsMargin: const EdgeInsets.all(16),
      controlsPadding: kIsWeb
          ? const EdgeInsets.all(12.0)
          : const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 4.0),
      dotsDecorator: const DotsDecorator(
        size: Size(10.0, 10.0),
        color: Color(0xFFBDBDBD),
        activeSize: Size(22.0, 10.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25.0)),
        ),
        activeColor: AppColors.button,
      ),
    );
  }
}
