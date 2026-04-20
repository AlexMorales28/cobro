import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/screens/editar_cliente_screen.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:intl/intl.dart';

class ListarClientesScreen extends StatefulWidget {
  const ListarClientesScreen({super.key});

  @override
  State<ListarClientesScreen> createState() => _ListarClientesScreenState();
}

class _ListarClientesScreenState extends State<ListarClientesScreen> {
  List<Cliente> _clientes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarClientes();
  }

  Future<void> _cargarClientes() async {
    setState(() => _cargando = true);

    final snapshot = await FirebaseFirestore.instance.collection('clientes').get();

    setState(() {
      _clientes = snapshot.docs.map((doc) {
        final data = doc.data();
        return Cliente.fromMap(doc.id, data);
      }).toList();
      _cargando = false;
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
        title: const Text('Lista de Clientes'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _clientes.isEmpty
              ? const Center(child: Text('No hay clientes registrados.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _clientes.length,
                  itemBuilder: (context, index) {
                    final cliente = _clientes[index];
                    return _buildClienteCard(cliente);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFDAA520),
        onPressed: _cargarClientes,
        child: const Icon(Icons.refresh),
        tooltip: 'Refrescar lista',
      ),
    );
  }

  Widget _buildClienteCard(Cliente cliente) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditarClienteScreen(cliente: cliente),
              ),
            );
            if (result == 'actualizar') {
              _cargarClientes();
            }
          },
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            title: Text(
              cliente.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Monto solicitado: ${formatearMoneda(cliente.montoSolicitado)}\n'
              'Estado: ${cliente.estadoPrestamo}',
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
      ),
    );
  }
}
