import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ClienteService {
  /// Guarda un nuevo cliente en Firestore
  static Future<bool> guardarCliente({
    required String nombre,
    required String direccion,
    required String telefono,
    required double montoSolicitado,
    required int cuotas,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      await FirebaseFirestore.instance.collection('clientes').add({
        'nombre': nombre.trim(),
        'direccion': direccion.trim(),
        'telefono': telefono.trim(),
        'montoSolicitado': montoSolicitado,
        'cuotasTotales': cuotas,
        'cuotasRestantes': cuotas,
        'cuotasPagadas': 0,
        'estadoPrestamo': 'Activo',
        'deudaActual': montoSolicitado * 1.2,
        'montoConInteres': montoSolicitado * 1.2,
        'cobradorId': null, // 👈 asignación automática al cobrador actual
        'ultimaVisita': null,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Edita la información de un cliente existente
  static Future<bool> editarCliente({
    required String id,
    required String nombre,
    required String direccion,
    required String telefono,
    required double montoPrestado,
    required int cuotasTotales,
    required int cuotasPagadas,
    required int cuotasRestantes,
    required String estadoPrestamo,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('clientes').doc(id).update({
        'nombre': nombre.trim(),
        'direccion': direccion.trim(),
        'telefono': telefono.trim(),
        'montoPrestado': montoPrestado,
        'cuotasTotales': cuotasTotales,
        'cuotasPagadas': cuotasPagadas,
        'cuotasRestantes': cuotasRestantes,
        'estadoPrestamo': estadoPrestamo.trim(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Asigna un cliente a un cobrador específico
  static Future<bool> asignarClienteACobrador(
    String clienteId,
    String cobradorId,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('clientes')
          .doc(clienteId)
          .update({'cobradorId': cobradorId});
      return true;
    } catch (_) {
      return false;
    }
  }

  static Stream<List<Map<String, dynamic>>> obtenerClientesPorCobrador(
    String cobradorId,
  ) {
    return FirebaseFirestore.instance
        .collection('clientes')
        .where('cobradorId', isEqualTo: cobradorId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList(),
        );
  }

  /// Devuelve una lista de clientes sin cobrador asignado
  static Stream<List<Map<String, dynamic>>> obtenerClientesSinCobrador() {
    return FirebaseFirestore.instance.collection('clientes').snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['cobradorId'] == null || data['cobradorId'] == '';
          })
          .map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'nombre': data['nombre'] ?? '',
              'direccion': data['direccion'] ?? '',
            };
          })
          .toList();
    });
  }
}
