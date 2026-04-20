import 'package:cloud_firestore/cloud_firestore.dart';

class ResumenCobrador {
  final int totalClientes;
  final double totalPrestado;
  final double totalCobrado;
  final int totalVisitas;
  final List<Map<String, dynamic>> clientes;

  ResumenCobrador({
    required this.totalClientes,
    required this.totalPrestado,
    required this.totalCobrado,
    required this.totalVisitas,
    required this.clientes,
  });
}

class EstadisticasService {
  static Future<ResumenCobrador> obtenerResumenPorCobrador(String cobradorId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('clientes')
        .where('cobradorId', isEqualTo: cobradorId)
        .get();

    double prestado = 0;
    double cobrado = 0;
    int visitas = 0;
    final listaClientes = <Map<String, dynamic>>[];

    await Future.wait(snapshot.docs.map((doc) async {
      final data = doc.data();
      final montoPrestado = (data['montoPrestado'] as num?)?.toDouble() ?? 0;
      prestado += montoPrestado;

      final pagos = await doc.reference.collection('pagos').get();
      for (var pago in pagos.docs) {
        cobrado += (pago['monto'] as num?)?.toDouble() ?? 0;
        visitas++;
      }

      listaClientes.add({
        'nombre': data['nombre'] ?? 'Sin nombre',
        'telefono': data['telefono'] ?? '',
        'direccion': data['direccion'] ?? '',
        'montoPrestado': montoPrestado,
        'cuotasPagadas': data['cuotasPagadas'] ?? 0,
        'cuotasRestantes': data['cuotasRestantes'] ?? 0,
        'estadoPrestamo': data['estadoPrestamo'] ?? '',
      });
    }));

    return ResumenCobrador(
      totalClientes: snapshot.docs.length,
      totalPrestado: prestado,
      totalCobrado: cobrado,
      totalVisitas: visitas,
      clientes: listaClientes,
    );
  }
}
