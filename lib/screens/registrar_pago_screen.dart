import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:servicio_cobro/models/cliente.dart';

class RegistrarPagoScreen extends StatefulWidget {
  final Cliente cliente;

  const RegistrarPagoScreen({super.key, required this.cliente});

  @override
  State<RegistrarPagoScreen> createState() => _RegistrarPagoScreenState();
}

class _RegistrarPagoScreenState extends State<RegistrarPagoScreen> {
  int cuotasPagadas = 1;
  bool _guardando = false;

  String formatearMoneda(double valor) {
    final formato = NumberFormat.simpleCurrency(locale: 'es_CO', name: 'COP');
    return formato.format(valor);
  }

  Future<void> _registrarPago() async {
    setState(() => _guardando = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final valorCuota = widget.cliente.montoSolicitado / widget.cliente.cuotasTotales;
      final montoTotal = valorCuota * cuotasPagadas;

      await FirebaseFirestore.instance
          .collection('clientes')
          .doc(widget.cliente.id)
          .collection('pagos')
          .add({
        'monto': montoTotal,
        'cuotasPagadas': cuotasPagadas,
        'fechaHora': DateTime.now(),
        'usuarioId': user?.uid,
      });

      if (!mounted) return;
      Navigator.pop(context, 'actualizar');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrar pago: $e')),
      );
    } finally {
      setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double valorCuota = widget.cliente.montoSolicitado / widget.cliente.cuotasTotales;
    double montoCalculado = valorCuota * cuotasPagadas;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Registrar Pago - ${widget.cliente.nombre}'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Valor por cuota: ${formatearMoneda(valorCuota)}',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 16),
                  Text('Cuotas restantes: ${widget.cliente.cuotasRestantes}',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Text('Cuotas a pagar:', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 10),
                      DropdownButton<int>(
                        value: cuotasPagadas,
                        items: List.generate(widget.cliente.cuotasRestantes, (index) {
                          final cuota = index + 1;
                          return DropdownMenuItem(value: cuota, child: Text('$cuota'));
                        }),
                        onChanged: (valor) => setState(() => cuotasPagadas = valor!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Total a pagar: ${formatearMoneda(montoCalculado)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _guardando ? null : _registrarPago,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDAA520),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _guardando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Registrar Pago'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
