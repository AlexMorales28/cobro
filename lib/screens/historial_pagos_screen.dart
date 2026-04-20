import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:intl/intl.dart';
import 'package:servicio_cobro/utils/formatter.dart';

class HistorialPagosScreen extends StatefulWidget {
  final Cliente cliente;

  const HistorialPagosScreen({super.key, required this.cliente});

  @override
  State<HistorialPagosScreen> createState() => _HistorialPagosScreenState();
}

class _HistorialPagosScreenState extends State<HistorialPagosScreen> {
  DateTime? fechaInicio;
  DateTime? fechaFin;

  bool estaEnRango(DateTime fecha) {
    if (fechaInicio != null && fechaFin != null) {
      return fecha.isAfter(fechaInicio!) && fecha.isBefore(fechaFin!);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Historial - ${widget.cliente.nombre}'),
        backgroundColor: const Color(0xFFDAA520),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Limpiar filtro',
            onPressed: () {
              setState(() {
                fechaInicio = null;
                fechaFin = null;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            tooltip: 'Filtrar por fecha',
            onPressed: () async {
              final rango = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );

              if (rango != null) {
                setState(() {
                  fechaInicio = rango.start;
                  fechaFin = rango.end.add(const Duration(days: 1));
                });
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('clientes')
            .doc(widget.cliente.id)
            .collection('pagos')
            .orderBy('fechaHora', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pagos = snapshot.data!.docs.where((doc) {
            final fecha = (doc['fechaHora'] as Timestamp?)?.toDate();
            return fecha != null && estaEnRango(fecha);
          }).toList();

          if (pagos.isEmpty) {
            return const Center(child: Text('No hay pagos registrados.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pagos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final pago = pagos[index].data() as Map<String, dynamic>;
              final monto = (pago['monto'] as num?)?.toDouble() ?? 0;
              final cuotas = pago['cuotasPagadas']?.toString() ?? '-';
              final fecha = (pago['fechaHora'] as Timestamp?)?.toDate();

              return Card(
                elevation: 4,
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
                            child: Icon(Icons.payments, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Pago de ${formatearMoneda(monto)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.check, size: 16, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text('Cuotas pagadas: $cuotas'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            fecha != null
                                ? DateFormat.yMd().add_jm().format(fecha)
                                : 'Fecha desconocida',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
