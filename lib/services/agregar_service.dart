import 'package:cloud_firestore/cloud_firestore.dart';

class AgregarService {
  final CollectionReference clientesRef =
      FirebaseFirestore.instance.collection('clientes');

  Future<void> agregarCliente({
    required String nombre,
    required String direccion,
    required String telefono,
    required double montoSolicitado,
    required int cuotas,
  }) async {
    await clientesRef.add({
      'nombre': nombre.trim(),
      'direccion': direccion.trim(),
      'telefono': telefono.trim(),
      'montoSolicitado': montoSolicitado,
      'cuotasTotales': cuotas,
      'cuotasRestantes': cuotas,
      'cuotasPagadas': 0,
      'estadoPrestamo': 'Activo',
    });
  }
}
