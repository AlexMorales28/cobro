class Cliente {
  String id;
  String nombre;
  String direccion;
  String telefono;
  double montoSolicitado;
  int cuotasTotales;
  int cuotasPagadas;
  int cuotasRestantes;
  String estadoPrestamo;
  double deudaActual; // 🆕 nuevo campo

  Cliente({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.telefono,
    required this.montoSolicitado,
    required this.cuotasTotales,
    required this.cuotasPagadas,
    required this.cuotasRestantes,
    required this.estadoPrestamo,
    required this.deudaActual,
  });

  factory Cliente.fromMap(String id, Map<String, dynamic> data) {
    final montoConInteres = (data['montoConInteres'] ?? (data['montoSolicitado'] ?? 0) * 1.2).toDouble();
    return Cliente(
      id: id,
      nombre: data['nombre'] ?? '',
      direccion: data['direccion'] ?? '',
      telefono: data['telefono'] ?? '',
      montoSolicitado: (data['montoSolicitado'] ?? 0).toDouble(),
      cuotasTotales: (data['cuotasTotales'] ?? 0).toInt(),
      cuotasPagadas: (data['cuotasPagadas'] ?? 0).toInt(),
      cuotasRestantes: (data['cuotasRestantes'] ?? 0).toInt(),
      estadoPrestamo: data['estadoPrestamo'] ?? '',
      deudaActual: (data['deudaActual'] ?? montoConInteres).toDouble(), // 🧠 fallback inteligente
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'direccion': direccion,
      'telefono': telefono,
      'montoSolicitado': montoSolicitado,
      'cuotasTotales': cuotasTotales,
      'cuotasPagadas': cuotasPagadas,
      'cuotasRestantes': cuotasRestantes,
      'estadoPrestamo': estadoPrestamo,
      'deudaActual': deudaActual,
    };
  }

  Cliente copyWith({
    String? id,
    String? nombre,
    String? direccion,
    String? telefono,
    double? montoSolicitado,
    int? cuotasTotales,
    int? cuotasPagadas,
    int? cuotasRestantes,
    String? estadoPrestamo,
    double? deudaActual,
  }) {
    return Cliente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
      montoSolicitado: montoSolicitado ?? this.montoSolicitado,
      cuotasTotales: cuotasTotales ?? this.cuotasTotales,
      cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
      cuotasRestantes: cuotasRestantes ?? this.cuotasRestantes,
      estadoPrestamo: estadoPrestamo ?? this.estadoPrestamo,
      deudaActual: deudaActual ?? this.deudaActual,
    );
  }

  double get montoConInteres => montoSolicitado * 1.2;
}
