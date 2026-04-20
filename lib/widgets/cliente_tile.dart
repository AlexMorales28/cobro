import 'package:flutter/material.dart';
import 'package:servicio_cobro/models/cliente.dart';

class ClienteTile extends StatelessWidget {
  final Cliente cliente;
  final bool seleccionado;
  final VoidCallback onTap;

  const ClienteTile({
    super.key,
    required this.cliente,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: seleccionado ? const Color(0xFFFFF9C4) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.person, color: Color(0xFFDAA520)),
        title: Text(cliente.nombre),
        subtitle: Text(cliente.direccion),
        trailing: Icon(
          seleccionado ? Icons.check_circle : Icons.radio_button_unchecked,
          color: seleccionado ? Colors.green : Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
