import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:servicio_cobro/services/cliente_service.dart';
import 'package:servicio_cobro/utils/ui_helpers.dart';

class AgregarClienteScreen extends StatefulWidget {
  const AgregarClienteScreen({super.key});

  @override
  State<AgregarClienteScreen> createState() => _AgregarClienteScreenState();
}

class _AgregarClienteScreenState extends State<AgregarClienteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _formatter = NumberFormat("#,##0.00", "es_CO");

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController direccionController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();
  final TextEditingController montoSolicitadoController =
      TextEditingController();
  final TextEditingController cuotasTotalesController = TextEditingController();

  double? montoConInteres;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    montoSolicitadoController.addListener(_actualizarMontoConInteres);
  }

  void _actualizarMontoConInteres() {
    final input = montoSolicitadoController.text
        .replaceAll('.', '')
        .replaceAll(',', '.');
    final monto = double.tryParse(input);
    if (monto != null && monto > 0) {
      setState(() {
        montoConInteres = monto * 1.2;
      });
    } else {
      setState(() => montoConInteres = null);
    }
  }

  Future<void> _guardarCliente() async {
    if (!_formKey.currentState!.validate()) return;

    final monto = double.parse(
      montoSolicitadoController.text.replaceAll('.', '').replaceAll(',', '.'),
    );
    final cuotas = int.parse(cuotasTotalesController.text.trim());

    setState(() => _guardando = true);

    final resultado = await ClienteService.guardarCliente(
      nombre: nombreController.text.trim(),
      direccion: direccionController.text.trim(),
      telefono: telefonoController.text.trim(),
      montoSolicitado: monto,
      cuotas: cuotas,
    );

    if (context.mounted) {
      if (resultado) {
        Navigator.pop(context, 'actualizar');
      } else {
        mostrarMensaje(context, 'Error al guardar');
      }
    }

    setState(() => _guardando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Agregar Cliente'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: nombreController,
                      decoration: inputDeco('Nombre', Icons.person),
                      validator:
                          (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Campo obligatorio'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: direccionController,
                      decoration: inputDeco('Dirección', Icons.home),
                      validator:
                          (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Campo obligatorio'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: telefonoController,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      decoration: inputDeco('Teléfono', Icons.phone).copyWith(
                        helperText: 'Debe tener exactamente 10 dígitos',
                        counterText: '', // Oculta el contador predeterminado
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return 'Campo obligatorio';
                        final digits = value.trim().replaceAll(
                          RegExp(r'\D'),
                          '',
                        );
                        if (digits.length != 10)
                          return 'Número de teléfono debe tener 10 dígitos';
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),
                    TextFormField(
                      controller: montoSolicitadoController,
                      keyboardType: TextInputType.number,
                      decoration: inputDeco(
                        'Monto solicitado (sin interés)',
                        Icons.attach_money,
                      ).copyWith(helperText: 'Usa punto o coma para decimales'),
                      validator: (value) {
                        final val = value
                            ?.replaceAll('.', '')
                            .replaceAll(',', '.');
                        final monto = double.tryParse(val ?? '');
                        if (val == null || val.trim().isEmpty)
                          return 'Campo obligatorio';
                        if (monto == null || monto <= 0)
                          return 'Monto inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cuotasTotalesController,
                      keyboardType: TextInputType.number,
                      decoration: inputDeco(
                        'Cuotas Totales',
                        Icons.format_list_numbered,
                      ).copyWith(
                        helperText: 'Debe ser un número entero mayor a 0',
                      ),
                      validator: (value) {
                        final cuotas = int.tryParse(value ?? '');
                        if (value == null || value.trim().isEmpty)
                          return 'Campo obligatorio';
                        if (cuotas == null || cuotas <= 0)
                          return 'Número inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    if (montoConInteres != null)
                      Text(
                        'Monto con interés (20%): ${_formatter.format(montoConInteres)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF444444),
                        ),
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDAA520),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _guardando ? null : _guardarCliente,
                        child:
                            _guardando
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : const Text('Guardar Cliente'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
