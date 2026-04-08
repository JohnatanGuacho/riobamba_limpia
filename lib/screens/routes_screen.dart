import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  GoogleMapController? _mapController;

  final LatLng _basePosition = const LatLng(-1.664799, -78.654602);

  final List<Map<String, dynamic>> _allPoints = [
    {
      'id': 'punto_1',
      'title': 'Mercado La Merced',
      'description': 'Acumulación alta de residuos',
      'priority': 'Alta',
      'position': const LatLng(-1.663900, -78.654200),
    },
    {
      'id': 'punto_2',
      'title': 'Av. Daniel León Borja',
      'description': 'Basura en la calzada',
      'priority': 'Media',
      'position': const LatLng(-1.661500, -78.652500),
    },
    {
      'id': 'punto_3',
      'title': 'Parque Sucre',
      'description': 'Residuos cerca del área peatonal',
      'priority': 'Alta',
      'position': const LatLng(-1.659200, -78.649800),
    },
    {
      'id': 'punto_4',
      'title': 'Barrio Yaruquíes',
      'description': 'Zona con recolección pendiente',
      'priority': 'Baja',
      'position': const LatLng(-1.657300, -78.646900),
    },
    {
      'id': 'punto_5',
      'title': 'Terminal Intercantonal',
      'description': 'Desechos acumulados en ingreso',
      'priority': 'Media',
      'position': const LatLng(-1.670100, -78.648700),
    },
  ];

  late List<Map<String, dynamic>> _optimizedRoute;

  @override
  void initState() {
    super.initState();
    _optimizedRoute = _generateOptimizedRoute();
  }

  int _priorityValue(String priority) {
    switch (priority) {
      case 'Alta':
        return 3;
      case 'Media':
        return 2;
      case 'Baja':
        return 1;
      default:
        return 0;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Alta':
        return Colors.redAccent;
      case 'Media':
        return Colors.orange;
      case 'Baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  double _priorityMarkerHue(String priority) {
    switch (priority) {
      case 'Alta':
        return BitmapDescriptor.hueRed;
      case 'Media':
        return BitmapDescriptor.hueOrange;
      case 'Baja':
        return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  double _calculateDistance(LatLng a, LatLng b) {
    const double earthRadiusKm = 6371.0;

    final double dLat = _degreesToRadians(b.latitude - a.latitude);
    final double dLng = _degreesToRadians(b.longitude - a.longitude);

    final double lat1 = _degreesToRadians(a.latitude);
    final double lat2 = _degreesToRadians(b.latitude);

    final double haversine =
        sin(dLat / 2) * sin(dLat / 2) +
        sin(dLng / 2) * sin(dLng / 2) * cos(lat1) * cos(lat2);

    final double c = 2 * atan2(sqrt(haversine), sqrt(1 - haversine));
    return earthRadiusKm * c;
  }

  List<Map<String, dynamic>> _generateOptimizedRoute() {
    final List<Map<String, dynamic>> pending = List<Map<String, dynamic>>.from(
      _allPoints,
    );
    final List<Map<String, dynamic>> ordered = [];

    LatLng currentPosition = _basePosition;

    while (pending.isNotEmpty) {
      pending.sort((a, b) {
        final int priorityCompare = _priorityValue(
          b['priority'] as String,
        ).compareTo(_priorityValue(a['priority'] as String));

        if (priorityCompare != 0) {
          return priorityCompare;
        }

        final double distanceA = _calculateDistance(
          currentPosition,
          a['position'] as LatLng,
        );
        final double distanceB = _calculateDistance(
          currentPosition,
          b['position'] as LatLng,
        );

        return distanceA.compareTo(distanceB);
      });

      final nextPoint = pending.removeAt(0);
      ordered.add(nextPoint);
      currentPosition = nextPoint['position'] as LatLng;
    }

    return ordered;
  }

  double _calculateTotalDistance() {
    if (_optimizedRoute.isEmpty) return 0.0;

    double total = 0.0;
    LatLng current = _basePosition;

    for (final point in _optimizedRoute) {
      final LatLng next = point['position'] as LatLng;
      total += _calculateDistance(current, next);
      current = next;
    }

    return total;
  }

  int _estimateTimeInMinutes(double distanceKm) {
    const double averageSpeedKmH = 18.0;
    final double hours = distanceKm / averageSpeedKmH;
    return (hours * 60).round();
  }

  Set<Marker> _buildMarkers() {
    final Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('base_recoleccion'),
        position: _basePosition,
        infoWindow: const InfoWindow(
          title: 'Base de recolección',
          snippet: 'Punto de salida del recolector',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    };

    for (int i = 0; i < _optimizedRoute.length; i++) {
      final point = _optimizedRoute[i];
      final priority = point['priority'] as String;

      markers.add(
        Marker(
          markerId: MarkerId(point['id'] as String),
          position: point['position'] as LatLng,
          infoWindow: InfoWindow(
            title: '${i + 1}. ${point['title']}',
            snippet: 'Prioridad: $priority',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            _priorityMarkerHue(priority),
          ),
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _buildPolylines() {
    final List<LatLng> polylineCoordinates = [
      _basePosition,
      ..._optimizedRoute.map((point) => point['position'] as LatLng),
    ];

    return {
      Polyline(
        polylineId: const PolylineId('ruta_optimizada'),
        points: polylineCoordinates,
        color: Colors.green,
        width: 6,
      ),
    };
  }

  void _goToBasePosition() {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _basePosition, zoom: 14.5),
      ),
    );
  }

  void _recalculateRoute() {
    setState(() {
      _optimizedRoute = _generateOptimizedRoute();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ruta recalculada con prioridades simuladas'),
      ),
    );
  }

  Widget _buildRouteCard({
    required int order,
    required String title,
    required String description,
    required String priority,
  }) {
    final color = _priorityColor(priority);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Text(
            '$order',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(description),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Prioridad: $priority',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
      ),
    );
  }

  Widget _infoBox({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int totalStops = _optimizedRoute.length;
    final double totalDistance = _calculateTotalDistance();
    final int estimatedMinutes = _estimateTimeInMinutes(totalDistance);

    return Scaffold(
      appBar: AppBar(title: const Text('Rutas optimizadas')),
      body: Column(
        children: [
          SizedBox(
            height: 240,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _basePosition,
                      zoom: 14.5,
                    ),
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },
                    markers: _buildMarkers(),
                    polylines: _buildPolylines(),
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'btn-location',
                        backgroundColor: Colors.white,
                        onPressed: _goToBasePosition,
                        child: const Icon(
                          Icons.my_location_rounded,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FloatingActionButton.small(
                        heroTag: 'btn-refresh',
                        backgroundColor: Colors.orange,
                        onPressed: _recalculateRoute,
                        child: const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
              decoration: const BoxDecoration(color: Color(0xFFF5F7FA)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumen de ruta recomendada',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _infoBox(
                          title: 'Paradas',
                          value: '$totalStops',
                          color: Colors.orange,
                          icon: Icons.location_on_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _infoBox(
                          title: 'Distancia',
                          value: '${totalDistance.toStringAsFixed(1)} km',
                          color: Colors.blue,
                          icon: Icons.route_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _infoBox(
                          title: 'Tiempo',
                          value: '$estimatedMinutes min',
                          color: Colors.green,
                          icon: Icons.access_time_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.priority_high_rounded, color: Colors.red),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Nivel de prioridad considerado en la optimización',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Orden sugerido de recolección',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _optimizedRoute.length,
                      itemBuilder: (context, index) {
                        final point = _optimizedRoute[index];
                        return _buildRouteCard(
                          order: index + 1,
                          title: point['title'] as String,
                          description: point['description'] as String,
                          priority: point['priority'] as String,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
