import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _descriptionController = TextEditingController();

  File? _selectedImage;
  bool _isSubmitting = false;
  bool _isGettingLocation = false;

  double? _latitude;
  double? _longitude;

  bool get _canSend =>
      !_isSubmitting &&
      !_isGettingLocation &&
      _descriptionController.text.trim().isNotEmpty &&
      _selectedImage != null &&
      _latitude != null &&
      _longitude != null;

  Future<void> _pickFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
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
                  'Adjuntar evidencia',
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

  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          _isGettingLocation = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Activa el GPS o la ubicación del dispositivo'),
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        setState(() {
          _isGettingLocation = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de ubicación denegado')),
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isGettingLocation = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'El permiso de ubicación fue denegado permanentemente. Actívalo en ajustes.',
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

      final Position? lastKnown = await Geolocator.getLastKnownPosition();

      if (lastKnown != null) {
        setState(() {
          _latitude = lastKnown.latitude;
          _longitude = lastKnown.longitude;
        });
      }

      final Position currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        _latitude = currentPosition.latitude;
        _longitude = currentPosition.longitude;
        _isGettingLocation = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ubicación capturada correctamente')),
      );
    } on TimeoutException {
      setState(() {
        _isGettingLocation = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La ubicación tardó demasiado. Intenta nuevamente en un lugar con mejor señal.',
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _isGettingLocation = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al obtener la ubicación: $e')),
      );
    }
  }

  Future<void> _submitReport() async {
    final formValid = _formKey.currentState?.validate() ?? false;

    if (!formValid) return;

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes adjuntar una imagen para enviar el reporte'),
        ),
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes capturar la ubicación antes de enviar'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reporte enviado correctamente\nLat: ${_latitude!.toStringAsFixed(6)} | Lng: ${_longitude!.toStringAsFixed(6)}',
        ),
      ),
    );

    _formKey.currentState?.reset();
    _descriptionController.clear();

    setState(() {
      _selectedImage = null;
      _latitude = null;
      _longitude = null;
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasLocation = _latitude != null && _longitude != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Reporte de punto crítico')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Descripción',
                      hintText: 'Describe el problema observado',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa una descripción';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedImage == null
                            ? Colors.grey.shade300
                            : Colors.green.shade300,
                      ),
                    ),
                    child: Column(
                      children: [
                        if (_selectedImage == null) ...[
                          Icon(
                            Icons.add_a_photo_rounded,
                            size: 44,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Adjuntar evidencia fotográfica',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ] else ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              _selectedImage!,
                              height: 220,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Imagen seleccionada correctamente',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _showImageSourceOptions,
                          icon: const Icon(Icons.upload_rounded),
                          label: Text(
                            _selectedImage == null
                                ? 'Seleccionar imagen o tomar foto'
                                : 'Cambiar imagen',
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selectedImage == null) ...[
                    const SizedBox(height: 10),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'La imagen es obligatoria para enviar el reporte.',
                        style: TextStyle(color: Colors.redAccent, fontSize: 13),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: hasLocation
                          ? Colors.green.withOpacity(0.08)
                          : Colors.blue.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: hasLocation
                            ? Colors.green.shade300
                            : Colors.blue.shade200,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              hasLocation
                                  ? Icons.my_location_rounded
                                  : Icons.location_searching_rounded,
                              color: hasLocation ? Colors.green : Colors.blue,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              hasLocation
                                  ? 'Coordenadas capturadas'
                                  : 'Capturar coordenadas',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (hasLocation) ...[
                          Text('Latitud: ${_latitude!.toStringAsFixed(6)}'),
                          const SizedBox(height: 6),
                          Text('Longitud: ${_longitude!.toStringAsFixed(6)}'),
                        ] else
                          const Text(
                            'Presiona el botón para obtener la latitud y longitud actuales.',
                          ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isGettingLocation
                                ? null
                                : _getCurrentLocation,
                            icon: _isGettingLocation
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : const Icon(Icons.gps_fixed_rounded),
                            label: Text(
                              _isGettingLocation
                                  ? 'Obteniendo coordenadas...'
                                  : hasLocation
                                  ? 'Actualizar coordenadas'
                                  : 'Capturar latitud y longitud',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!hasLocation) ...[
                    const SizedBox(height: 10),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'La latitud y longitud son obligatorias para enviar el reporte.',
                        style: TextStyle(color: Colors.redAccent, fontSize: 13),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _canSend ? _submitReport : null,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.3,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        _isSubmitting ? 'Enviando...' : 'Enviar reporte',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
