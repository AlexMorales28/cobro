import 'package:flutter/material.dart';
import 'package:servicio_cobro/services/dashboard_service.dart';
import 'package:servicio_cobro/utils/formatter.dart';
import 'package:servicio_cobro/widgets/estadistica_card.dart';

class DashboardCobradorScreen extends StatefulWidget {
  const DashboardCobradorScreen({super.key});

  @override
  State<DashboardCobradorScreen> createState() => _DashboardCobradorScreenState();
}

class _DashboardCobradorScreenState extends State<DashboardCobradorScreen> {
  int totalCobros = 0;
  double totalDineroCobrado = 0;
  int clientesVisitados = 0;
  int clientesVisitadosHoy = 0;
  int clientesVisitadosSemana = 0;
  int clientesVisitadosMes = 0;
  double totalCobradoHoy = 0;
  double totalCobradoSemana = 0;
  double totalCobradoMes = 0;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final datos = await DashboardService.obtenerResumenCobrador();

    if (!mounted) return;

    setState(() {
      totalCobros = datos.totalCobros;
      totalDineroCobrado = datos.totalDineroCobrado;
      clientesVisitados = datos.clientesVisitados;
      clientesVisitadosHoy = datos.clientesVisitadosHoy;
      clientesVisitadosSemana = datos.clientesVisitadosSemana;
      clientesVisitadosMes = datos.clientesVisitadosMes;
      totalCobradoHoy = datos.totalCobradoHoy;
      totalCobradoSemana = datos.totalCobradoSemana;
      totalCobradoMes = datos.totalCobradoMes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Dashboard del Cobrador'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: RefreshIndicator(
        onRefresh: _cargarDatos,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            EstadisticaCard('Total de cobros', '$totalCobros', Icons.receipt_long),
            const SizedBox(height: 20),
            EstadisticaCard('Dinero cobrado total', formatearMoneda(totalDineroCobrado), Icons.attach_money),
            const SizedBox(height: 20),
            EstadisticaCard('Clientes visitados total', '$clientesVisitados', Icons.people),
            const SizedBox(height: 20),
            EstadisticaCard('Visitados hoy', '$clientesVisitadosHoy', Icons.today),
            const SizedBox(height: 20),
            EstadisticaCard('Visitados esta semana', '$clientesVisitadosSemana', Icons.calendar_view_week),
            const SizedBox(height: 20),
            EstadisticaCard('Visitados este mes', '$clientesVisitadosMes', Icons.calendar_month),
            const SizedBox(height: 20),
            EstadisticaCard('Cobrado hoy', formatearMoneda(totalCobradoHoy), Icons.today),
            const SizedBox(height: 20),
            EstadisticaCard('Cobrado esta semana', formatearMoneda(totalCobradoSemana), Icons.date_range),
            const SizedBox(height: 20),
            EstadisticaCard('Cobrado este mes', formatearMoneda(totalCobradoMes), Icons.calendar_month),
          ],
        ),
      ),
    );
  }
}
