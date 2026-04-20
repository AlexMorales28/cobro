import 'package:flutter/material.dart';
import 'package:servicio_cobro/services/dashboard_service.dart';
import 'package:servicio_cobro/utils/formatter.dart';
import 'package:servicio_cobro/widgets/estadistica_card.dart';

class DashboardAdminScreen extends StatefulWidget {
  const DashboardAdminScreen({super.key});

  @override
  State<DashboardAdminScreen> createState() => _DashboardAdminScreenState();
}

class _DashboardAdminScreenState extends State<DashboardAdminScreen> {
  int totalClientes = 0;
  double totalPrestado = 0;
  double totalRecuperado = 0;
  double porcentajeMorosidad = 0;
  double totalCobradoHoy = 0;
  double totalCobradoSemana = 0;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final datos = await DashboardService.obtenerResumenAdministrador();
    setState(() {
      totalClientes = datos.totalClientes;
      totalPrestado = datos.totalPrestado;
      totalRecuperado = datos.totalRecuperado;
      porcentajeMorosidad = datos.porcentajeMorosidad;
      totalCobradoHoy = datos.totalCobradoHoy;
      totalCobradoSemana = datos.totalCobradoSemana;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Dashboard Administrador'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: RefreshIndicator(
        onRefresh: _cargarDatos,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            EstadisticaCard('Clientes con préstamo', '$totalClientes', Icons.group),
            const SizedBox(height: 20),
            EstadisticaCard('Total prestado', formatearMoneda(totalPrestado), Icons.trending_up),
            const SizedBox(height: 20),
            EstadisticaCard('Total recuperado', formatearMoneda(totalRecuperado), Icons.check_circle),
            const SizedBox(height: 20),
            EstadisticaCard('Cobrado hoy', formatearMoneda(totalCobradoHoy), Icons.today),
            const SizedBox(height: 20),
            EstadisticaCard('Cobrado esta semana', formatearMoneda(totalCobradoSemana), Icons.date_range),
            const SizedBox(height: 20),
            EstadisticaCard('Morosidad', '${porcentajeMorosidad.toStringAsFixed(2)}%', Icons.warning_amber),
          ],
        ),
      ),
    );
  }
}
