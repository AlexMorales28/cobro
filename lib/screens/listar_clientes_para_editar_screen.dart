import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/screens/agregar_cliente_screen.dart';
import 'package:servicio_cobro/screens/vistar_clientes_screen.dart';
import 'package:intl/intl.dart';

class ListarClientesParaEditarScreen extends StatefulWidget {
  const ListarClientesParaEditarScreen({super.key});

  @override
  State<ListarClientesParaEditarScreen> createState() =>
      _ListarClientesParaEditarScreenState();
}

class _ListarClientesParaEditarScreenState extends State<ListarClientesParaEditarScreen> {
  String busqueda = '';

  String formatearMoneda(double valor) {
    final formato = NumberFormat.simpleCurrency(locale: 'es_CO', name: 'COP');
    return formato.format(valor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Clientes Registrados'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar cliente por nombre...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (valor) {
                setState(() {
                  busqueda = valor.trim().toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('clientes').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                final filtrados = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final nombre = (data['nombre'] ?? '').toString().toLowerCase();
                  return nombre.contains(busqueda);
                }).toList();

                if (filtrados.isEmpty) {
                  return const Center(child: Text('No hay clientes disponibles.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), // espacio inferior extra
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    final clienteDoc = filtrados[index];
                    final data = clienteDoc.data() as Map<String, dynamic>;
                    final cliente = Cliente.fromMap(clienteDoc.id, data);

                    final cuota = cliente.cuotasTotales > 0
                        ? cliente.montoConInteres / cliente.cuotasTotales
                        : 0;
                    final deuda = cliente.montoConInteres - (cliente.cuotasPagadas * cuota);

                    return Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 50), 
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
                            Text('Deuda actual: ${formatearMoneda(deuda)}'),
                            const SizedBox(height: 14),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => VistaClienteScreen(cliente: cliente),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.remove_red_eye, size: 18),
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
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AgregarClienteScreen()),
          );
          if (resultado == 'actualizar') {
            setState(() {});
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo cliente'),
        backgroundColor: const Color(0xFFDAA520),
      ),
    );
  }
}
