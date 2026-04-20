import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/services/usuario_service.dart';

class CobradorStreamBuilder extends StatelessWidget {
  final String filtroNombre;
  final void Function(String id, String nombre) onSeleccionar;
  final bool mostrarCantidadClientes;

  const CobradorStreamBuilder({
    super.key,
    required this.filtroNombre,
    required this.onSeleccionar,
    this.mostrarCantidadClientes = false,
  });

  Future<int> _obtenerCantidadClientes(String cobradorId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('clientes')
        .where('cobradorId', isEqualTo: cobradorId)
        .get();
    return snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: UsuarioService.obtenerCobradoresStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final cobradores = UsuarioService.filtrarPorNombre(snapshot.data ?? [], filtroNombre);

        if (cobradores.isEmpty) {
          return const Center(child: Text('No hay cobradores disponibles.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemCount: cobradores.length,
          itemBuilder: (context, index) {
            final cobrador = cobradores[index];
            return FutureBuilder<int>(
              future: mostrarCantidadClientes
                  ? _obtenerCantidadClientes(cobrador['id'])
                  : Future.value(0),
              builder: (context, snapshotCantidad) {
                final cantidadTexto = mostrarCantidadClientes
                    ? 'Clientes: ${snapshotCantidad.data ?? 0}'
                    : '';
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFDAA520),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(cobrador['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cobrador['email'], style: const TextStyle(color: Colors.black54)),
                        if (mostrarCantidadClientes) Text(cantidadTexto),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFFDAA520)),
                    onTap: () => onSeleccionar(cobrador['id'], cobrador['nombre']),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
