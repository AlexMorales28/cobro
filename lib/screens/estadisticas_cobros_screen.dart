import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/services/pago_service.dart';

class EstadisticasCobrosScreen extends StatefulWidget {
  final Cliente cliente;

  const EstadisticasCobrosScreen({super.key, required this.cliente});

  @override
  State<EstadisticasCobrosScreen> createState() => _EstadisticasCobrosScreenState();
}

class _EstadisticasCobrosScreenState extends State<EstadisticasCobrosScreen> {
  List<FlSpot> spots = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final pagos = await PagoService.obtenerMontosComoSpots(widget.cliente.id);
    setState(() {
      spots = pagos;
    });
  }

  LineChartData generarGrafica() {
    return LineChartData(
      gridData: FlGridData(show: true),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 40),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Pago ${value.toInt() + 1}', style: const TextStyle(fontSize: 10)),
            ),
          ),
        ),
      ),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: Colors.orange.shade700,
          barWidth: 3,
          dotData: FlDotData(show: true),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Gráfica de Cobros - ${widget.cliente.nombre}'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: spots.isEmpty
            ? const Center(child: Text('Aún no hay pagos registrados.'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Progreso de cobros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(child: LineChart(generarGrafica())),
                ],
              ),
      ),
    );
  }
}
