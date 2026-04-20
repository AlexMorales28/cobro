import 'package:flutter/material.dart';
import 'package:servicio_cobro/screens/dashboard_cobrador_screen.dart';
import 'package:servicio_cobro/screens/listar_personas_cobrar_screen.dart';
import 'package:servicio_cobro/screens/reportar_averia_screen.dart';
import 'package:servicio_cobro/services/auth_service.dart';
import 'package:servicio_cobro/screens/login_screen.dart';
import 'package:servicio_cobro/widgets/menu_tile.dart';

class CobradorHomeScreen extends StatelessWidget {
  const CobradorHomeScreen({super.key});

  void _cerrarSesion(BuildContext context) async {
    await AuthService().logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Panel del Cobrador'),
        backgroundColor: const Color(0xFFDAA520),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => _cerrarSesion(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            MenuTile(
              icon: Icons.list,
              label: 'Personas a Cobrar',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ListarPersonasCobrarScreen(),
                  ),
                );
              },
            ),
            MenuTile(
              icon: Icons.analytics,
              label: 'Mi Dashboard',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DashboardCobradorScreen(),
                  ),
                );
              },
            ),
            MenuTile(
              icon: Icons.build,
              label: 'Reportar Avería',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportarAveriaScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
