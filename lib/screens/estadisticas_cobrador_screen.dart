import 'package:flutter/material.dart';
import 'package:servicio_cobro/services/estadisticas_service.dart';

class EstadisticasCobradorScreen extends StatefulWidget {
  final String cobradorId;
  final String cobradorNombre;
  final String cobradorCorreo;

  const EstadisticasCobradorScreen({
    super.key,
    required this.cobradorId,
    required this.cobradorNombre,
    required this.cobradorCorreo,
  });

  @override
  State<EstadisticasCobradorScreen> createState() => _EstadisticasCobradorScreenState();
}

class _EstadisticasCobradorScreenState extends State<EstadisticasCobradorScreen> {
  int totalClientes = 0;
  double totalPrestado = 0;
  double totalCobrado = 0;
  int totalVisitas = 0;
  List<Map<String, dynamic>> clientes = [];

  @override
  void initState() {
    super.initState();
    _cargarEstadisticas();
  }

  Future<void> _cargarEstadisticas() async {
    final resumen = await EstadisticasService.obtenerResumenPorCobrador(widget.cobradorId);
    setState(() {
      totalClientes = resumen.totalClientes;
      totalPrestado = resumen.totalPrestado;
      totalCobrado = resumen.totalCobrado;
      totalVisitas = resumen.totalVisitas;
      clientes = resumen.clientes;
    });
  }

  String formatoCOP(double valor) {
    return '\$${valor.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Estadísticas - ${widget.cobradorNombre}'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Correo: ${widget.cobradorCorreo}', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          Text('Total de clientes: $totalClientes', style: const TextStyle(fontSize: 16)),
          Text('Total prestado: ${formatoCOP(totalPrestado)}', style: const TextStyle(fontSize: 16)),
          Text('Total cobrado: ${formatoCOP(totalCobrado)}', style: const TextStyle(fontSize: 16)),
          Text('Visitas hechas (pagos): $totalVisitas', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 24),
          const Divider(),
          const Text('Clientes asignados:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...clientes.map((cliente) => Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFDAA520),
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              cliente['nombre'],
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: cliente['estadoPrestamo'] == 'Pagado' ? Colors.green[100] : Colors.orange[100],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cliente['estadoPrestamo'],
                              style: TextStyle(
                                fontSize: 12,
                                color: cliente['estadoPrestamo'] == 'Pagado' ? Colors.green[800] : Colors.orange[800],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 16, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(cliente['telefono']),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.home, size: 16, color: Colors.grey),
                          const SizedBox(width: 6),
                          Expanded(child: Text(cliente['direccion'])),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Monto prestado: ${formatoCOP(cliente['montoPrestado'])}'),
                      Text('Cuotas: ${cliente['cuotasPagadas']} pagadas, ${cliente['cuotasRestantes']} restantes'),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
