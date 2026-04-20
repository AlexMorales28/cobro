import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/screens/detalle_cliente_screen.dart';
import 'package:intl/intl.dart';

class ListarPersonasCobrarScreen extends StatefulWidget {
  const ListarPersonasCobrarScreen({super.key});

  @override
  State<ListarPersonasCobrarScreen> createState() => _ListarPersonasCobrarScreenState();
}

class _ListarPersonasCobrarScreenState extends State<ListarPersonasCobrarScreen> {
  List<Cliente> _clientes = [];
  List<Cliente> _clientesFiltrados = [];
  bool _cargando = true;
  final TextEditingController _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _busquedaController.addListener(_filtrarClientes);
    _cargarClientes();
  }

Future<void> _cargarClientes() async {
  setState(() => _cargando = true);

  final uid = FirebaseFirestore.instance.app.options.projectId; // ← Esto NO es el UID real
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final snapshot = await FirebaseFirestore.instance
      .collection('clientes')
      .where('cobradorId', isEqualTo: user.uid)
      .get();

  setState(() {
    _clientes = snapshot.docs
        .map((doc) => Cliente.fromMap(doc.id, doc.data()))
        .where((cliente) => cliente.estadoPrestamo != 'Pagado')
        .toList();

    _clientesFiltrados = _clientes;
    _cargando = false;
  });
}


  void _filtrarClientes() {
    final query = _busquedaController.text.toLowerCase();
    setState(() {
      _clientesFiltrados = _clientes.where((cliente) {
        return cliente.nombre.toLowerCase().contains(query);
      }).toList();
    });
  }

  String formatearMoneda(double valor) {
    final formato = NumberFormat.simpleCurrency(locale: 'es_CO', name: 'COP');
    return formato.format(valor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Clientes a Cobrar'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                hintText: 'Buscar cliente por nombre...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _clientesFiltrados.isEmpty
                    ? const Center(
                        child: Text(
                          '🎉 Todos los clientes ya han pagado.',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _clientesFiltrados.length,
                        itemBuilder: (context, index) {
                          final cliente = _clientesFiltrados[index];
                          final valorCuota = cliente.montoConInteres / cliente.cuotasTotales;
                          final deudaPendiente = valorCuota * cliente.cuotasRestantes;

                          return Card(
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
                                          cliente.nombre,
                                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: cliente.estadoPrestamo == 'Pagado' ? Colors.green[100] : Colors.orange[100],
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          cliente.estadoPrestamo,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: cliente.estadoPrestamo == 'Pagado' ? Colors.green[800] : Colors.orange[800],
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
                                      Text(cliente.telefono),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.home, size: 16, color: Colors.grey),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(cliente.direccion)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text('Monto solicitado: ${formatearMoneda(cliente.montoSolicitado)}'),
                                  Text('Monto con interés: ${formatearMoneda(cliente.montoConInteres)}'),
                                  Text('Deuda actual: ${formatearMoneda(deudaPendiente.toDouble())}'),
                                  const SizedBox(height: 14),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton.icon(
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => DetalleClienteScreen(cliente: cliente),
                                          ),
                                        );
                                        if (result == 'actualizar') {
                                          await _cargarClientes();
                                        }
                                      },
                                      icon: const Icon(Icons.chevron_right, size: 18),
                                      label: const Text('Ver detalles'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFFDAA520),
                                        side: const BorderSide(color: Color(0xFFDAA520)),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFDAA520),
        onPressed: _cargarClientes,
        tooltip: 'Refrescar lista',
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
