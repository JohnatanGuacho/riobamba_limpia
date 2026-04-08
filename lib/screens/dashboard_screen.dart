import 'package:flutter/material.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel municipal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.15,
              children: const [
                StatCard(
                  value: '124',
                  label: 'Reportes recibidos',
                  icon: Icons.report_problem_rounded,
                  color: Colors.orange,
                ),
                StatCard(
                  value: '18',
                  label: 'Puntos críticos',
                  icon: Icons.place_rounded,
                  color: Colors.red,
                ),
                StatCard(
                  value: '11',
                  label: 'Rutas activas',
                  icon: Icons.route_rounded,
                  color: Colors.blue,
                ),
                StatCard(
                  value: '76%',
                  label: 'Cobertura diaria',
                  icon: Icons.check_circle_rounded,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Estado general',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      '• La zona Centro presenta la mayor acumulación de residuos.',
                    ),
                    SizedBox(height: 8),
                    Text('• Se recomienda priorizar las rutas de la mañana.'),
                    SizedBox(height: 8),
                    Text(
                      '• Los reportes ciudadanos han aumentado en las últimas 24 horas.',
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
