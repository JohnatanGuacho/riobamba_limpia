import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ClassifyScreen extends StatefulWidget {
  const ClassifyScreen({super.key});

  @override
  State<ClassifyScreen> createState() => _ClassifyScreenState();
}

class _ClassifyScreenState extends State<ClassifyScreen> {
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  bool _isLoading = false;
  bool _wasAnalyzed = false;

  String _tipoResiduo = '';
  String _confianza = '';
  String _recomendacion = '';

  Future<void> _pickFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _wasAnalyzed = false;
          _tipoResiduo = '';
          _confianza = '';
          _recomendacion = '';
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir la galería: $e')),
      );
    }
  }

  Future<void> _pickFromCamera() async {
    final cameraPermission = await Permission.camera.request();

    if (!cameraPermission.isGranted) {
      if (cameraPermission.isPermanentlyDenied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'El permiso de cámara fue denegado permanentemente. Actívalo en ajustes.',
            ),
            action: SnackBarAction(
              label: 'Ajustes',
              onPressed: () {
                openAppSettings();
              },
            ),
          ),
        );
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes conceder permiso para usar la cámara'),
        ),
      );
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _wasAnalyzed = false;
          _tipoResiduo = '';
          _confianza = '';
          _recomendacion = '';
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo abrir la cámara: $e')));
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Selecciona una opción',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.photo_library_rounded),
                  ),
                  title: const Text('Elegir de galería'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromGallery();
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.camera_alt_rounded),
                  ),
                  title: const Text('Tomar foto'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromCamera();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero debes seleccionar una imagen')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    final resultados = [
      {
        'tipo': 'Plástico',
        'recomendacion': 'Depositar en contenedor de reciclaje para plásticos.',
      },
      {
        'tipo': 'Orgánico',
        'recomendacion': 'Depositar en contenedor de residuos orgánicos.',
      },
      {
        'tipo': 'Vidrio',
        'recomendacion': 'Colocar en un contenedor especial para vidrio.',
      },
      {
        'tipo': 'Cartón',
        'recomendacion': 'Ubicar en contenedor de papel y cartón.',
      },
      {
        'tipo': 'Residuo peligroso',
        'recomendacion':
            'Requiere tratamiento especial y recolección diferenciada.',
      },
    ];

    final random = Random();
    final resultado = resultados[random.nextInt(resultados.length)];
    final confianza = 85 + random.nextInt(14);

    setState(() {
      _isLoading = false;
      _wasAnalyzed = true;
      _tipoResiduo = resultado['tipo']!;
      _recomendacion = resultado['recomendacion']!;
      _confianza = '$confianza%';
    });
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
      _wasAnalyzed = false;
      _tipoResiduo = '';
      _confianza = '';
      _recomendacion = '';
    });
  }

  Widget _buildResultRow({required String title, required String value}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 14,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '$title: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clasificación de residuos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.green.shade100),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  if (_selectedImage == null) ...[
                    Icon(
                      Icons.image_outlined,
                      size: 80,
                      color: Colors.green.shade700,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Selecciona una imagen o toma una foto para identificar el tipo de residuo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ] else ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.file(
                        _selectedImage!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _showImageSourceOptions,
                      icon: const Icon(Icons.add_photo_alternate_rounded),
                      label: Text(
                        _selectedImage == null
                            ? 'Seleccionar imagen o tomar foto'
                            : 'Cambiar imagen',
                      ),
                    ),
                  ),
                  if (_selectedImage != null) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _analyzeImage,
                        icon: const Icon(Icons.analytics_rounded),
                        label: Text(
                          _isLoading ? 'Analizando...' : 'Analizar imagen',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: _clearImage,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Quitar imagen'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (_isLoading)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 14),
                      Text(
                        'Procesando imagen...',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            if (_wasAnalyzed)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.recycling_rounded, color: Colors.green),
                          SizedBox(width: 10),
                          Text(
                            'Resultado del análisis',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildResultRow(
                        title: 'Tipo de residuo',
                        value: _tipoResiduo,
                      ),
                      const SizedBox(height: 10),
                      _buildResultRow(
                        title: 'Nivel de confianza',
                        value: _confianza,
                      ),
                      const SizedBox(height: 10),
                      _buildResultRow(
                        title: 'Recomendación',
                        value: _recomendacion,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
