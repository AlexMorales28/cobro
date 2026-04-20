import 'package:flutter/material.dart';
import 'package:servicio_cobro/services/cliente_service.dart';

class AsignarClientesScreen extends StatefulWidget {
  final String cobradorId;
  final String cobradorNombre;

  const AsignarClientesScreen({
    super.key,
    required this.cobradorId,
    required this.cobradorNombre,
  });

  @override
  State<AsignarClientesScreen> createState() => _AsignarClientesScreenState();
}

class _AsignarClientesScreenState extends State<AsignarClientesScreen> {
  String busquedaCliente = '';
  bool mostrarSinCobrador = true;

  void _asignarCliente(String clienteId) async {
  final resultado = await ClienteService.asignarClienteACobrador(clienteId, widget.cobradorId);
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(resultado ? 'Cliente asignado correctamente' : 'Error al asignar cliente')),
  );
  if (resultado) Navigator.pop(context, 'actualizar');
}


  Stream<List<Map<String, dynamic>>> _obtenerClientes() {
    return mostrarSinCobrador
      ? ClienteService.obtenerClientesSinCobrador()
      : ClienteService.obtenerClientesPorCobrador(widget.cobradorId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('${mostrarSinCobrador ? 'Asignar' : 'Reasignar'} Clientes a ${widget.cobradorNombre}'),
        backgroundColor: const Color(0xFFDAA520),
        actions: [
          IconButton(
            icon: Icon(mostrarSinCobrador ? Icons.swap_horiz : Icons.refresh_outlined),
            tooltip: mostrarSinCobrador ? 'Cambiar a Reasignar' : 'Cambiar a Asignar',
            onPressed: () => setState(() => mostrarSinCobrador = !mostrarSinCobrador),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar cliente...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (valor) => setState(() => busquedaCliente = valor.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _obtenerClientes(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final clientes = snapshot.data!
                    .where((cliente) => cliente['nombre'].toString().toLowerCase().contains(busquedaCliente))
                    .toList();

                if (clientes.isEmpty) {
                  return const Center(child: Text('No hay clientes disponibles.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: clientes.length,
                  itemBuilder: (context, index) {
                    final cliente = clientes[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          title: Text(cliente['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(cliente['direccion'] ?? 'Sin dirección'),
                          trailing: IconButton(
                            icon: Icon(mostrarSinCobrador ? Icons.person_add_alt_1 : Icons.swap_horiz),
                            tooltip: mostrarSinCobrador ? 'Asignar' : 'Reasignar',
                            onPressed: () => _asignarCliente(cliente['id']),
                          ),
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
    );
  }
}
