import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:scancar/pages/camara.dart';
import 'package:scancar/pages/colors.dart';
import 'package:scancar/pages/galeria.dart';
import 'package:scancar/pages/inicio.dart';
import 'package:scancar/pages/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización no-bloqueante de Firebase
  Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ).then((_) {
    print("✅ Firebase inicializado correctamente");
  }).catchError((error) {
    print("❌ Error al inicializar Firebase: $error");
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryDark,
        colorScheme: ColorScheme.light(
          primary: AppColors.primaryDark,
          secondary: AppColors.accent,
          background: AppColors.background,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primaryDark,
          titleTextStyle: TextStyle(
            color: AppColors.textLight,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: AppColors.textLight),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: AppColors.primaryDark,
          selectedItemColor: AppColors.accentBright,
          unselectedItemColor: AppColors.accentLight,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class BarradeOpciones extends StatefulWidget {
  const BarradeOpciones({super.key});

  @override
  State<BarradeOpciones> createState() => _BarradeOpcionesState();
}

class _BarradeOpcionesState extends State<BarradeOpciones> {
  int _index = 0;
  final List<Widget> _opciones = const [
    Inicio(),
    Galeria(),
    Camara()
  ];

  void _onItemSelect(int index) {
    setState(() {
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("SCANCAR",
          style: TextStyle(
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: _opciones.elementAt(_index),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library_outlined),
            activeIcon: Icon(Icons.photo_library),
            label: 'Galería',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt_outlined),
            activeIcon: Icon(Icons.camera_alt),
            label: 'Cámara',
          ),
        ],
        currentIndex: _index,
        onTap: _onItemSelect,
      ),
    );
  }
}