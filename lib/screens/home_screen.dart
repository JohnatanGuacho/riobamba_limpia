import 'package:flutter/material.dart';
import '../widgets/menu_card.dart';
import '../widgets/stat_card.dart';
import 'classify_screen.dart';
import 'dashboard_screen.dart';
import 'report_screen.dart';
import 'routes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('EcoRiobamba')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderBanner(),
              const SizedBox(height: 24),
              Text('Resumen rápido', style: textTheme.headlineMedium),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.15,
                children: const [
                  StatCard(
                    value: '27',
                    label: 'Reportes activos',
                    icon: Icons.warning_amber_rounded,
                    color: Colors.orange,
                  ),
                  StatCard(
                    value: '8',
                    label: 'Zonas críticas',
                    icon: Icons.location_on_rounded,
                    color: Colors.redAccent,
                  ),
                  StatCard(
                    value: '5',
                    label: 'Rutas sugeridas',
                    icon: Icons.route_rounded,
                    color: Colors.blue,
                  ),
                  StatCard(
                    value: '92%',
                    label: 'Precisión estimada',
                    icon: Icons.analytics_rounded,
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text('Módulos principales', style: textTheme.headlineMedium),
              const SizedBox(height: 14),
              MenuCard(
                title: 'Clasificación de residuos',
                subtitle: 'Detecta el tipo de residuo a partir de una imagen.',
                icon: Icons.camera_alt_rounded,
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ClassifyScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              MenuCard(
                title: 'Reportar acumulación ilegal',
                subtitle: 'Registra puntos críticos con ubicación y evidencia.',
                icon: Icons.add_location_alt_rounded,
                color: Colors.redAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReportScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              MenuCard(
                title: 'Rutas optimizadas',
                subtitle: 'Visualiza recorridos sugeridos de recolección.',
                icon: Icons.route_rounded,
                color: Colors.blue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RoutesScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              MenuCard(
                title: 'Panel municipal',
                subtitle: 'Consulta métricas generales y estado del sistema.',
                icon: Icons.dashboard_rounded,
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.recycling_rounded, size: 50, color: Colors.white),
          SizedBox(height: 16),
          Text(
            'EcoRiobamba',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Sistema inteligente para la gestión de residuos sólidos',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Monitorea reportes ciudadanos, clasifica residuos y mejora las rutas de recolección en Riobamba.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}
