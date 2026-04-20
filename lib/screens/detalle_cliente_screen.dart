import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/screens/historial_pagos_screen.dart';
import 'package:servicio_cobro/services/pago_service.dart';
import 'package:servicio_cobro/utils/formatter.dart';

class DetalleClienteScreen extends StatefulWidget {
  final Cliente cliente;
  const DetalleClienteScreen({super.key, required this.cliente});

  @override
  State<DetalleClienteScreen> createState() => _DetalleClienteScreenState();
}

class _DetalleClienteScreenState extends State<DetalleClienteScreen> {
  final TextEditingController montoController = TextEditingController();
  bool _guardando = false;

  Future<void> _registrarAbono() async {
    final montoTexto = montoController.text.trim().replaceAll(',', '.');
    final double monto = double.tryParse(montoTexto) ?? 0;

    final cliente = widget.cliente;
    final double deudaPendiente = cliente.deudaActual;

    if (monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El abono debe ser mayor a 0.')),
      );
      return;
    }

    if (monto > deudaPendiente) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Solo se tomarán ${formatearMoneda(deudaPendiente)}. El excedente no se registrará.')),
      );
    }

    setState(() => _guardando = true);
    final exito = await PagoService.registrarPago(cliente, monto);

    if (!mounted) return;

    if (exito) {
      final doc = await FirebaseFirestore.instance.collection('clientes').doc(cliente.id).get();
      final actualizado = Cliente.fromMap(doc.id, doc.data()!);

      setState(() {
        widget.cliente.cuotasPagadas = actualizado.cuotasPagadas;
        widget.cliente.cuotasRestantes = actualizado.cuotasRestantes;
        widget.cliente.estadoPrestamo = actualizado.estadoPrestamo;
        widget.cliente.deudaActual = doc.data()?['deudaActual'] ?? actualizado.montoConInteres;
      });

      montoController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pago registrado correctamente.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al registrar el pago.')),
      );
    }

    setState(() => _guardando = false);
  }

  Widget _infoItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[700]),
          const SizedBox(width: 10),
          Expanded(
            child: Text('$label: $value', style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cliente = widget.cliente;
    final valorCuota = cliente.montoConInteres / cliente.cuotasTotales;
    final saldoPendiente = cliente.deudaActual;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Detalle - ${cliente.nombre}'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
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
                        cliente.nombre,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: cliente.estadoPrestamo == 'Pagado'
                            ? Colors.green[100]
                            : Colors.orange[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cliente.estadoPrestamo,
                        style: TextStyle(
                          fontSize: 12,
                          color: cliente.estadoPrestamo == 'Pagado'
                              ? Colors.green[800]
                              : Colors.orange[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 30),
                _infoItem('Teléfono', cliente.telefono, Icons.phone),
                _infoItem('Dirección', cliente.direccion, Icons.home),
                _infoItem('Monto solicitado', formatearMoneda(cliente.montoSolicitado), Icons.money_off),
                _infoItem('Monto con interés (20%)', formatearMoneda(cliente.montoConInteres), Icons.monetization_on),
                _infoItem('Valor por cuota', formatearMoneda(valorCuota), Icons.payments),
                _infoItem('Cuotas totales', '${cliente.cuotasTotales}', Icons.list),
                _infoItem('Cuotas pagadas', '${cliente.cuotasPagadas}', Icons.check_circle),
                _infoItem('Cuotas restantes', '${cliente.cuotasRestantes}', Icons.timelapse),
                _infoItem('Deuda pendiente', formatearMoneda(saldoPendiente), Icons.warning),
                const SizedBox(height: 30),
                TextField(
                  controller: montoController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Monto a abonar',
                    helperText: 'Saldo restante: ${formatearMoneda(saldoPendiente)}',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: _guardando
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                              )
                            : const Text('Registrar pago'),
                        onPressed: _guardando ? null : _registrarAbono,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDAA520),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.history),
                        label: const Text('Ver historial'),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HistorialPagosScreen(cliente: cliente),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDAA520),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    );
  }
}
