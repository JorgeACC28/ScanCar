import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'imageclasificationhelper.dart';
import 'infocarroscreen.dart';

class ClasificacionScreen extends StatefulWidget {
  const ClasificacionScreen({super.key});

  @override
  State<ClasificacionScreen> createState() => _ClasificacionScreenState();
}

class _ClasificacionScreenState extends State<ClasificacionScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  String? _carroDetectado;
  bool _cargando = false;
  final ImageClassificationHelper _helper = ImageClassificationHelper();

  @override
  void initState() {
    super.initState();
    _helper.initHelper();
  }

  Future<void> _clasificarImagen() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    setState(() {
      _cargando = true;
      _imageFile = File(pickedFile.path);
    });

    final bytes = await pickedFile.readAsBytes();
    final image = img.decodeImage(bytes)!;

    final resultado = await _helper.inferenceImage(image);
    final topResult = resultado.entries.reduce((a, b) => a.value > b.value ? a : b);

    setState(() {
      _carroDetectado = topResult.key;
      _cargando = false;
    });

    _mostrarDialogoInformacion(topResult.key);
  }

  void _mostrarDialogoInformacion(String nombreCarro) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Carro detectado: $nombreCarro"),
        content: Text("¿Deseas ver más información?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InfoCarroScreen(nombreCarro: nombreCarro, carName: '', carInfo: '',),
                ),
              );
            },
            child: const Text("Ver información"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _helper.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clasificación de Carros')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_imageFile != null)
              Image.file(_imageFile!, height: 250),

            const SizedBox(height: 20),

            if (_cargando)
              const CircularProgressIndicator()
            else if (_carroDetectado != null)
              Text(
                'Carro detectado: $_carroDetectado',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

            const Spacer(),

            ElevatedButton.icon(
              onPressed: _clasificarImagen,
              icon: const Icon(Icons.image_search),
              label: const Text('Seleccionar imagen'),
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            ),
          ],
        ),
      ),
    );
  }
}
