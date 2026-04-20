import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/models/cliente.dart';

class RegistrarCobroScreen extends StatefulWidget {
  final Cliente cliente;

  const RegistrarCobroScreen({super.key, required this.cliente});

  @override
  State<RegistrarCobroScreen> createState() => _RegistrarCobroScreenState();
}

class _RegistrarCobroScreenState extends State<RegistrarCobroScreen> {
  final TextEditingController montoController = TextEditingController();
  String metodoSeleccionado = 'Efectivo';
  bool _guardando = false;

  Future<void> _guardarCobro() async {
    final montoTexto = montoController.text.trim();
    final double monto = double.tryParse(montoTexto) ?? 0;

    if (monto <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido.')),
      );
      return;
    }

    setState(() => _guardando = true);

    try {
      final pagosRef = FirebaseFirestore.instance
          .collection('clientes')
          .doc(widget.cliente.id)
          .collection('pagos');

      await pagosRef.add({
        'monto': monto,
        'metodoPago': metodoSeleccionado,
        'fechaHora': DateTime.now(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cobro registrado.')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Registrar Cobro - ${widget.cliente.nombre}'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: montoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto recibido',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: metodoSeleccionado,
              items: const [
                DropdownMenuItem(value: 'Efectivo', child: Text('Efectivo')),
                DropdownMenuItem(value: 'Transferencia', child: Text('Transferencia')),
              ],
              onChanged: (value) => setState(() => metodoSeleccionado = value!),
              decoration: const InputDecoration(
                labelText: 'Método de pago',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            _guardando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _guardarCobro,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDAA520),
                    ),
                    child: const Text('Guardar Cobro'),
                  ),
          ],
        ),
      ),
    );
  }
}
