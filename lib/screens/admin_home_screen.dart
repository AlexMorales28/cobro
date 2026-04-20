import 'package:flutter/material.dart';
import 'package:servicio_cobro/services/auth_service.dart';
import 'package:servicio_cobro/screens/login_screen.dart';
import 'package:servicio_cobro/widgets/menu_tile.dart';
import 'package:servicio_cobro/screens/dashboard_admin_screen.dart';
import 'package:servicio_cobro/screens/listar_clientes_para_editar_screen.dart';
import 'package:servicio_cobro/screens/asignar_clientes_a_cobrador_screen.dart';
import 'package:servicio_cobro/screens/listar_cobradores_screen.dart';
import 'package:servicio_cobro/screens/listar_usuarios_screen.dart'; // 👈 nuevo import

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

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
        
        title: const Text('Panel de Administrador'),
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
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            MenuTile(
              icon: Icons.dashboard,
              label: 'Dashboard',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DashboardAdminScreen()),
              ),
            ),
            MenuTile(
              icon: Icons.people,
              label: 'Clientes',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ListarClientesParaEditarScreen()),
              ),
            ),
            MenuTile(
              icon: Icons.assignment_ind,
              label: 'Asignar Clientes',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AsignarClientesACobradorScreen()),
              ),
            ),
            MenuTile(
              icon: Icons.manage_accounts,
              label: 'Ver Cobradores',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ListarCobradoresScreen()),
              ),
            ),
            MenuTile(
              icon: Icons.supervised_user_circle_outlined,
              label: 'Ver Usuarios',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ListarUsuariosScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
