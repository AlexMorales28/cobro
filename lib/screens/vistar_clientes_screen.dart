import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/screens/editar_cliente_screen.dart';
import 'package:servicio_cobro/screens/historial_pagos_screen.dart';
import 'package:servicio_cobro/widgets/info_item.dart';
import 'package:servicio_cobro/utils/formatter.dart';

class VistaClienteScreen extends StatelessWidget {
  final Cliente cliente;

  const VistaClienteScreen({super.key, required this.cliente});

  Future<void> _eliminarCliente(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('¿Eliminar Cliente?'),
            content: const Text(
              'Esta acción eliminará al cliente de forma permanente.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Eliminar'),
              ),
            ],
          ),
    );

    if (confirmar == true) {
      await FirebaseFirestore.instance
          .collection('clientes')
          .doc(cliente.id)
          .delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cliente eliminado correctamente')),
        );
        Navigator.pop(context, 'actualizar');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final montoConInteres = cliente.montoConInteres;
    final valorCuota = montoConInteres / cliente.cuotasTotales;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Detalle del Cliente'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFDAA520),
                          radius: 22,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            cliente.nombre,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                cliente.estadoPrestamo == 'Pagado'
                                    ? Colors.green[100]
                                    : Colors.orange[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            cliente.estadoPrestamo,
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  cliente.estadoPrestamo == 'Pagado'
                                      ? Colors.green[800]
                                      : Colors.orange[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    InfoItem(
                      icon: Icons.phone,
                      label: 'Teléfono',
                      value: cliente.telefono,
                    ),
                    InfoItem(
                      icon: Icons.home,
                      label: 'Dirección',
                      value: cliente.direccion,
                    ),
                    const Divider(),
                    InfoItem(
                      icon: Icons.attach_money,
                      label: 'Monto solicitado',
                      value: formatearMoneda(cliente.montoSolicitado),
                    ),
                    InfoItem(
                      icon: Icons.monetization_on,
                      label: 'Monto con interés',
                      value: formatearMoneda(montoConInteres),
                    ),
                    InfoItem(
                      icon: Icons.payments,
                      label: 'Valor por cuota',
                      value: formatearMoneda(valorCuota),
                    ),
                    const Divider(),
                    InfoItem(
                      icon: Icons.list,
                      label: 'Cuotas totales',
                      value: '${cliente.cuotasTotales}',
                    ),
                    InfoItem(
                      icon: Icons.check_circle,
                      label: 'Cuotas pagadas',
                      value: '${cliente.cuotasPagadas}',
                    ),
                    InfoItem(
                      icon: Icons.timelapse,
                      label: 'Cuotas restantes',
                      value: '${cliente.cuotasRestantes}',
                    ),
                    const SizedBox(height: 12),
                    InfoItem(
                      icon: Icons.info_outline,
                      label: 'Estado del préstamo',
                      value: cliente.estadoPrestamo,
                    ),
                    const SizedBox(height: 30),
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.edit, color: Colors.white),
                            label: const Text(
                              'Editar información',
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) =>
                                          EditarClienteScreen(cliente: cliente),
                                ),
                              );
                              if (result == 'actualizar' && context.mounted) {
                                Navigator.pop(context, 'actualizar');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDAA520),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.history,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Ver historial de pagos',
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => HistorialPagosScreen(
                                        cliente: cliente,
                                      ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.delete, color: Colors.white),
                            label: const Text(
                              'Eliminar cliente',
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () => _eliminarCliente(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
