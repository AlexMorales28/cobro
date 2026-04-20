import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ---------------------- MODELO: ADMINISTRADOR ----------------------
class ResumenDashboard {
  final int totalClientes;
  final double totalPrestado;
  final double totalRecuperado;
  final double porcentajeMorosidad;
  final double totalCobradoHoy;
  final double totalCobradoSemana;

  ResumenDashboard({
    required this.totalClientes,
    required this.totalPrestado,
    required this.totalRecuperado,
    required this.porcentajeMorosidad,
    required this.totalCobradoHoy,
    required this.totalCobradoSemana,
  });
}

/// ---------------------- FUNCIÓN: ADMINISTRADOR ----------------------
class DashboardService {
  static Future<ResumenDashboard> obtenerResumenAdministrador() async {
    final clientesSnapshot = await FirebaseFirestore.instance.collection('clientes').get();

    int totalClientes = 0;
    double totalPrestado = 0;
    double totalRecuperado = 0;
    int cuotasTotales = 0;
    int cuotasRestantes = 0;
    double cobradoHoy = 0;
    double cobradoSemana = 0;

    DateTime ahora = DateTime.now();
    DateTime inicioHoy = DateTime(ahora.year, ahora.month, ahora.day);
    DateTime inicioSemana = inicioHoy.subtract(Duration(days: inicioHoy.weekday - 1));

    for (var clienteDoc in clientesSnapshot.docs) {
      final cliente = clienteDoc.data();
      final montoPrestado = (cliente['montoSolicitado'] as num?)?.toDouble() ?? 0;
      final cuotas = (cliente['cuotasTotales'] ?? 0) as int;
      final cuotasRest = (cliente['cuotasRestantes'] ?? 0) as int;

      totalClientes++;
      totalPrestado += montoPrestado;
      cuotasTotales += cuotas;
      cuotasRestantes += cuotasRest;

      final pagosSnapshot = await clienteDoc.reference.collection('pagos').get();
      for (var pago in pagosSnapshot.docs) {
        final data = pago.data();
        final monto = (data['monto'] as num?)?.toDouble() ?? 0;
        final fecha = (data['fechaHora'] as Timestamp?)?.toDate() ?? DateTime(2000);

        totalRecuperado += monto;
        if (fecha.isAfter(inicioHoy)) cobradoHoy += monto;
        if (fecha.isAfter(inicioSemana)) cobradoSemana += monto;
      }
    }

    double morosidad = cuotasTotales > 0
        ? (cuotasRestantes / cuotasTotales) * 100
        : 0;

    return ResumenDashboard(
      totalClientes: totalClientes,
      totalPrestado: totalPrestado,
      totalRecuperado: totalRecuperado,
      porcentajeMorosidad: morosidad,
      totalCobradoHoy: cobradoHoy,
      totalCobradoSemana: cobradoSemana,
    );
  }

  /// ---------------------- FUNCIÓN: COBRADOR (CON FILTRO POR UID) ----------------------
  static Future<ResumenCobrador> obtenerResumenCobrador() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return ResumenCobrador.vacio();
    }

    final clientesSnapshot = await FirebaseFirestore.instance
        .collection('clientes')
        .where('cobradorId', isEqualTo: uid)
        .get();

    int cobros = 0;
    double dineroTotal = 0;
    double cobradoHoy = 0;
    double cobradoSemana = 0;
    double cobradoMes = 0;

    int visitados = 0;
    int visitadosHoy = 0;
    int visitadosSemana = 0;
    int visitadosMes = 0;

    DateTime ahora = DateTime.now();
    DateTime inicioHoy = DateTime(ahora.year, ahora.month, ahora.day);
    DateTime inicioSemana = inicioHoy.subtract(Duration(days: inicioHoy.weekday - 1));
    DateTime inicioMes = DateTime(ahora.year, ahora.month, 1);

    for (var clienteDoc in clientesSnapshot.docs) {
      final cliente = clienteDoc.data();

      final ultimaVisita = (cliente['ultimaVisita'] as Timestamp?)?.toDate();
      if (ultimaVisita != null) {
        visitados++;
        if (ultimaVisita.isAfter(inicioHoy)) visitadosHoy++;
        if (ultimaVisita.isAfter(inicioSemana)) visitadosSemana++;
        if (ultimaVisita.isAfter(inicioMes)) visitadosMes++;
      }

      final pagosSnapshot = await clienteDoc.reference.collection('pagos').get();
      cobros += pagosSnapshot.size;

      for (var pago in pagosSnapshot.docs) {
        final data = pago.data();
        final monto = (data['monto'] as num?)?.toDouble() ?? 0;
        final fecha = (data['fechaHora'] as Timestamp?)?.toDate() ?? DateTime(2000);

        dineroTotal += monto;
        if (fecha.isAfter(inicioHoy)) cobradoHoy += monto;
        if (fecha.isAfter(inicioSemana)) cobradoSemana += monto;
        if (fecha.isAfter(inicioMes)) cobradoMes += monto;
      }
    }

    return ResumenCobrador(
      totalCobros: cobros,
      totalDineroCobrado: dineroTotal,
      clientesVisitados: visitados,
      clientesVisitadosHoy: visitadosHoy,
      clientesVisitadosSemana: visitadosSemana,
      clientesVisitadosMes: visitadosMes,
      totalCobradoHoy: cobradoHoy,
      totalCobradoSemana: cobradoSemana,
      totalCobradoMes: cobradoMes,
    );
  }
}

/// ---------------------- MODELO: COBRADOR ----------------------
class ResumenCobrador {
  final int totalCobros;
  final double totalDineroCobrado;
  final int clientesVisitados;
  final int clientesVisitadosHoy;
  final int clientesVisitadosSemana;
  final int clientesVisitadosMes;
  final double totalCobradoHoy;
  final double totalCobradoSemana;
  final double totalCobradoMes;

  ResumenCobrador({
    required this.totalCobros,
    required this.totalDineroCobrado,
    required this.clientesVisitados,
    required this.clientesVisitadosHoy,
    required this.clientesVisitadosSemana,
    required this.clientesVisitadosMes,
    required this.totalCobradoHoy,
    required this.totalCobradoSemana,
    required this.totalCobradoMes,
  });

  factory ResumenCobrador.vacio() {
    return ResumenCobrador(
      totalCobros: 0,
      totalDineroCobrado: 0,
      clientesVisitados: 0,
      clientesVisitadosHoy: 0,
      clientesVisitadosSemana: 0,
      clientesVisitadosMes: 0,
      totalCobradoHoy: 0,
      totalCobradoSemana: 0,
      totalCobradoMes: 0,
    );
  }
}
