import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/widgets/cliente_tile.dart';

class ReasignarClientesScreen extends StatefulWidget {
  final String nuevoCobradorId;
  final String nuevoCobradorNombre;

  const ReasignarClientesScreen({
    super.key,
    required this.nuevoCobradorId,
    required this.nuevoCobradorNombre,
  });

  @override
  State<ReasignarClientesScreen> createState() => _ReasignarClientesScreenState();
}

class _ReasignarClientesScreenState extends State<ReasignarClientesScreen> {
  String? cobradorOrigenId;
  List<Map<String, dynamic>> cobradores = [];
  List<Cliente> clientes = [];
  final List<Cliente> seleccionados = [];
  bool cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarCobradores();
  }

  Future<void> _cargarCobradores() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('usuarios')
        .where('rol', isEqualTo: 'Cobrador')
        .get();

    final items = snapshot.docs
        .where((d) => d.id != widget.nuevoCobradorId)
        .map((doc) => {
              'id': doc.id,
              'nombre': doc['nombre'] ?? 'Sin nombre',
            })
        .toList();

    setState(() => cobradores = items);
  }

  Future<void> _cargarClientesDelOrigen(String cobradorId) async {
    setState(() {
      clientes = [];
      seleccionados.clear();
      cargando = true;
    });

    final snapshot = await FirebaseFirestore.instance
        .collection('clientes')
        .where('cobradorId', isEqualTo: cobradorId)
        .get();

    final lista = snapshot.docs
        .map((doc) => Cliente.fromMap(doc.id, doc.data()))
        .toList();

    setState(() {
      clientes = lista;
      cargando = false;
    });
  }

  Future<void> _reasignarClientes() async {
    if (seleccionados.isEmpty) return;
    setState(() => cargando = true);

    final batch = FirebaseFirestore.instance.batch();
    for (var cliente in seleccionados) {
      final ref = FirebaseFirestore.instance.collection('clientes').doc(cliente.id);
      batch.update(ref, {'cobradorId': widget.nuevoCobradorId});
    }

    await batch.commit();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clientes reasignados correctamente')),
      );
      await _cargarClientesDelOrigen(cobradorOrigenId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: Text('Reasignar a ${widget.nuevoCobradorNombre}'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Selecciona el cobrador de origen',
                border: OutlineInputBorder(),
              ),
              value: cobradorOrigenId,
              items: cobradores.map<DropdownMenuItem<String>>((cobrador) {
                return DropdownMenuItem<String>(
                  value: cobrador['id'],
                  child: Text(cobrador['nombre']),
                );
              }).toList(),
              onChanged: (valor) {
                setState(() => cobradorOrigenId = valor);
                if (valor != null) _cargarClientesDelOrigen(valor);
              },
            ),
          ),
          if (cargando)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ),
          if (!cargando && clientes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Checkbox(
                    value: seleccionados.length == clientes.length,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          seleccionados.clear();
                          seleccionados.addAll(clientes);
                        } else {
                          seleccionados.clear();
                        }
                      });
                    },
                  ),
                  const Text("Seleccionar todos"),
                ],
              ),
            ),
          if (!cargando && clientes.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: clientes.length,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemBuilder: (_, index) {
                  final cliente = clientes[index];
                  final seleccionado = seleccionados.contains(cliente);
                  return ClienteTile(
                    cliente: cliente,
                    seleccionado: seleccionado,
                    onTap: () {
                      setState(() {
                        if (seleccionado) {
                          seleccionados.remove(cliente);
                        } else {
                          seleccionados.add(cliente);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Reasignar Clientes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDAA520),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: cargando || seleccionados.isEmpty ? null : _reasignarClientes,
              ),
            ),
          )
        ],
      ),
    );
  }
}
