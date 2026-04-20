import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:servicio_cobro/models/cliente.dart';

class PagoService {
  /// Registra un nuevo pago del cliente y actualiza su estado financiero
static Future<bool> registrarPago(Cliente cliente, double monto) async {
  try {
    final user = FirebaseAuth.instance.currentUser;
    final clienteRef = FirebaseFirestore.instance.collection('clientes').doc(cliente.id);

    final snapshot = await clienteRef.get();
    final data = snapshot.data()!;
    final double montoConInteres = (data['montoConInteres'] ?? cliente.montoConInteres).toDouble();
    final double valorCuota = montoConInteres / cliente.cuotasTotales;
    double deudaActual = (data['deudaActual'] ?? montoConInteres).toDouble();

    if (deudaActual <= 0) return false;

    // No permitir pagar más de lo que se debe
    double montoFinal = monto.clamp(0, deudaActual);

    // Calcular cuotas pagadas con el nuevo total abonado
    final double totalPagado = montoConInteres - (deudaActual - montoFinal);
    final int nuevasCuotasPagadas = (totalPagado / valorCuota).floor();
    final int nuevasCuotasRestantes = cliente.cuotasTotales - nuevasCuotasPagadas;
    final String nuevoEstado = (deudaActual - montoFinal) <= 0 ? 'Pagado' : 'Pendiente';

    // Guardar el pago real en subcolección
    await clienteRef.collection('pagos').add({
      'monto': montoFinal,
      'fechaHora': DateTime.now(),
      'usuarioId': user?.uid,
      'cuotasPagadas': nuevasCuotasPagadas,
    });

    // Actualizar datos del cliente
    await clienteRef.update({
      'deudaActual': deudaActual - montoFinal,
      'cuotasPagadas': nuevasCuotasPagadas,
      'cuotasRestantes': nuevasCuotasRestantes,
      'estadoPrestamo': nuevoEstado,
      'ultimaVisita': DateTime.now(),
    });

    return true;
  } catch (_) {
    return false;
  }
}


  /// Devuelve los pagos como puntos para una gráfica de progreso
  static Future<List<FlSpot>> obtenerMontosComoSpots(String clienteId) async {
    final pagosSnapshot = await FirebaseFirestore.instance
        .collection('clientes')
        .doc(clienteId)
        .collection('pagos')
        .orderBy('fechaHora')
        .get();

    List<FlSpot> spots = [];
    int index = 0;

    for (var doc in pagosSnapshot.docs) {
      final data = doc.data();
      final monto = (data['monto'] as num?)?.toDouble() ?? 0;
      spots.add(FlSpot(index.toDouble(), monto));
      index++;
    }

    return spots;
  }

  /// Devuelve los pagos con detalles para historial (stream en tiempo real)
  static Stream<List<Map<String, dynamic>>> obtenerPagosCliente(String clienteId) {
    return FirebaseFirestore.instance
        .collection('clientes')
        .doc(clienteId)
        .collection('pagos')
        .orderBy('fechaHora', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'monto': (data['monto'] as num?)?.toDouble() ?? 0,
              'cuotasPagadas': data['cuotasPagadas'] ?? 0,
              'fecha': (data['fechaHora'] as Timestamp?)?.toDate(),
            };
          }).toList();
        });
  }
}
