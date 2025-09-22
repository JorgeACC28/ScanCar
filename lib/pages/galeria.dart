import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'AppOpenHelper.dart';
import 'colors.dart';
import 'imageclasificationhelper.dart';
import 'infocarroscreen.dart';

class Galeria extends StatefulWidget {
  const Galeria({super.key});

  @override
  State<Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<Galeria> {
  ImageClassificationHelper? imageClassificationHelper;
  final imagePicker = ImagePicker();
  String? imagePath;
  img.Image? image;
  Map<String, double>? classification;
  String? nombreCarroDetectado;
  bool cameraIsAvailable = Platform.isAndroid || Platform.isIOS;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    imageClassificationHelper = ImageClassificationHelper();
    imageClassificationHelper!.initHelper();
  }

  Future<void> abrirGaleria() async {
    cleanResult();
    final result = await imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (result != null) {
      setState(() => isLoading = true);
      imagePath = result.path;
      await processImage();
      setState(() => isLoading = false);
    }
  }

  void cleanResult() {
    imagePath = null;
    image = null;
    classification = null;
    nombreCarroDetectado = null;
    setState(() {});
  }

  Future<void> processImage() async {
    if (imagePath == null) return;

    try {
      final imageData = File(imagePath!).readAsBytesSync();
      image = img.decodeImage(imageData);

      classification = await imageClassificationHelper?.inferenceImage(image!);

      if (classification != null && classification!.isNotEmpty) {
        final top = classification!.entries.reduce((a, b) => a.value > b.value ? a : b);
        nombreCarroDetectado = top.key.toUpperCase();
      }

      setState(() {});
    } catch (e) {
      print("Error procesando imagen: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al procesar imagen: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _open3DModelApp() async {
    if (nombreCarroDetectado == null) return;

    setState(() => isLoading = true);
    try {
      final success = await AppOpenerHelper.openCarModelApp(nombreCarroDetectado!);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No hay aplicación 3D para ${nombreCarroDetectado!}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al abrir app 3D: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _build3DModelButton() {
    if (!AppOpenerHelper.has3DModelApp(nombreCarroDetectado ?? '')) {
      return const SizedBox();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          backgroundColor: Colors.blue[800],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        onPressed: _open3DModelApp,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.view_in_ar, size: 24),
            const SizedBox(width: 10),
            Text(
              "Ver modelo 3D del ${nombreCarroDetectado!}",
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _obtenerInfoCarro(String carroNombre) async {
    try {
      final nombreLimpio = carroNombre.replaceAll(RegExp(r'[0-9]'), '').trim();
      final nombreFinal = nombreLimpio.split(' ').first.toUpperCase();

      DocumentSnapshot doc = await _firestore.collection('Carros').doc('datos').get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('Buscando: $nombreFinal en campos: ${data.keys}');

        if (data.containsKey(nombreFinal)) {
          return data[nombreFinal] as String?;
        } else {
          for (var key in data.keys) {
            if (key.contains(nombreFinal)) {
              return data[key] as String?;
            }
          }
        }
      }
      return null;
    } catch (e) {
      print("Error al obtener información: $e");
      return null;
    }
  }

  @override
  void dispose() {
    imageClassificationHelper?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Galería", style: TextStyle(color: AppColors.textLight)),
        backgroundColor: AppColors.primaryDark,
        iconTheme: const IconThemeData(color: AppColors.textLight),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: abrirGaleria,
        tooltip: 'Abrir galería',
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.photo_library, color: AppColors.textLight),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (imagePath != null) _buildImagePreview(),
          if (classification != null) _buildClassificationResults(),
          if (nombreCarroDetectado != null) ...[
            _buildInfoButton(),
            _build3DModelButton(), // Nuevo botón 3D
          ],
          if (imagePath == null) _buildEmptyState(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(Icons.photo_library, size: 80, color: AppColors.accent.withOpacity(0.3)),
          const SizedBox(height: 20),
          Text(
            'No hay imagen seleccionada',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Presiona el botón para seleccionar una imagen de tu galería',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.accentLight, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(imagePath!),
          height: 250,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildClassificationResults() {
    return Column(
      children: [
        Text(
          "Resultados de clasificación:",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        ...classification!.entries
            .toList()
            .sorted((a, b) => b.value.compareTo(a.value))
            .take(3)
            .map((entry) => _buildClassificationItem(entry))
            .toList(),
      ],
    );
  }

  Widget _buildClassificationItem(MapEntry<String, double> entry) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentLight.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.accent, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            entry.key.toUpperCase(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "${(entry.value * 100).toStringAsFixed(1)}%",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoButton() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: AppColors.primaryDark.withOpacity(0.3),
        ),
        onPressed: () => _mostrarInfoCarro(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.car_repair, size: 24),
            const SizedBox(width: 10),
            Text(
              "Ver detalles del ${nombreCarroDetectado!}",
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _mostrarInfoCarro(BuildContext context) async {
    if (nombreCarroDetectado == null) return;

    setState(() => isLoading = true);
    final infoCarro = await _obtenerInfoCarro(nombreCarroDetectado!);
    setState(() => isLoading = false);

    if (!mounted) return;

    if (infoCarro != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InfoCarroScreen(
            carName: nombreCarroDetectado!,
            carInfo: infoCarro,
            nombreCarro: nombreCarroDetectado!,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se encontró información para ${nombreCarroDetectado!}'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

extension on List<MapEntry<String, double>> {
  List<MapEntry<String, double>> sorted(int Function(MapEntry<String, double>, MapEntry<String, double>) compare) {
    final list = toList();
    list.sort(compare);
    return list;
  }
}