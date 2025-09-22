import 'dart:async';
import 'package:flutter/material.dart';
import 'package:scancar/main.dart';
import 'colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Inicia el temporizador inmediatamente
    Timer(const Duration(seconds: 4), _navegarAHome);
  }

  void _navegarAHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const BarradeOpciones(),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Precarga la imagen sin bloquear la UI
    precacheImage(const AssetImage('assets/carro-deportivo.png'), context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/carro-deportivo.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 30),
            Text(
              'SCANCAR',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textLight,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Identificación de vehículos con IA',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.accentLight,
              ),
            ),
            const SizedBox(height: 50),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentBright),
            ),
          ],
        ),
      ),
    );
  }
}