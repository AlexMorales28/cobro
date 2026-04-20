import 'package:flutter/material.dart';

class EstadisticaCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;

  const EstadisticaCard(this.titulo, this.valor, this.icono, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icono, size: 32, color: Colors.orange.shade800),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(valor, style: const TextStyle(fontSize: 18)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
