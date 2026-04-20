import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Panel Principal'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildCard(
              context,
              icon: Icons.person_add,
              label: 'Agregar Cliente',
              color: Colors.orange[400],
              onTap: () {
                // TODO: Redirigir a pantalla de agregar cliente
              },
            ),
            _buildCard(
              context,
              icon: Icons.attach_money,
              label: 'Registrar Cobro',
              color: Colors.green[400],
              onTap: () {
                // TODO: Redirigir a pantalla de cobros
              },
            ),
            _buildCard(
              context,
              icon: Icons.bar_chart,
              label: 'Estadísticas',
              color: Colors.blue[300],
              onTap: () {
                // TODO: Redirigir a pantalla de estadísticas
              },
            ),
            _buildCard(
              context,
              icon: Icons.warning,
              label: 'Reportar Falla',
              color: Colors.red[300],
              onTap: () {
                // TODO: Redirigir a pantalla de reporte de averías
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color? color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }
}
