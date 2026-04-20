import 'package:flutter/material.dart';
import 'package:servicio_cobro/models/cliente.dart';
import 'package:servicio_cobro/services/cliente_service.dart';
import 'package:servicio_cobro/utils/ui_helpers.dart';

class EditarClienteScreen extends StatefulWidget {
  final Cliente cliente;

  const EditarClienteScreen({super.key, required this.cliente});

  @override
  State<EditarClienteScreen> createState() => _EditarClienteScreenState();
}

class _EditarClienteScreenState extends State<EditarClienteScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nombreController;
  late TextEditingController direccionController;
  late TextEditingController telefonoController;
  late TextEditingController montoPrestadoController;
  late TextEditingController cuotasTotalesController;
  late TextEditingController cuotasPagadasController;
  late TextEditingController cuotasRestantesController;
  late TextEditingController estadoPrestamoController;

  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final c = widget.cliente;
    nombreController = TextEditingController(text: c.nombre);
    direccionController = TextEditingController(text: c.direccion);
    telefonoController = TextEditingController(text: c.telefono);
    montoPrestadoController = TextEditingController(
      text: c.montoSolicitado.toString(),
    );
    cuotasTotalesController = TextEditingController(
      text: c.cuotasTotales.toString(),
    );
    cuotasPagadasController = TextEditingController(
      text: c.cuotasPagadas.toString(),
    );
    cuotasRestantesController = TextEditingController(
      text: c.cuotasRestantes.toString(),
    );
    estadoPrestamoController = TextEditingController(text: c.estadoPrestamo);
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    final total = int.parse(cuotasTotalesController.text.trim());
    final pagadas = int.parse(cuotasPagadasController.text.trim());
    final restantes = int.parse(cuotasRestantesController.text.trim());

    if (pagadas > total) {
      mostrarMensaje(
        context,
        'Las cuotas pagadas no pueden ser mayores que las totales.',
      );
      return;
    }

    if (restantes != total - pagadas) {
      mostrarMensaje(
        context,
        'Las cuotas restantes deben ser igual a Cuotas Totales - Cuotas Pagadas.',
      );
      return;
    }

    setState(() => _guardando = true);

    final exito = await ClienteService.editarCliente(
      id: widget.cliente.id,
      nombre: nombreController.text.trim(),
      direccion: direccionController.text.trim(),
      telefono: telefonoController.text.trim(),
      montoPrestado: double.parse(montoPrestadoController.text.trim()),
      cuotasTotales: total,
      cuotasPagadas: pagadas,
      cuotasRestantes: restantes,
      estadoPrestamo: estadoPrestamoController.text.trim(),
    );

    if (!mounted) return;

    if (exito) {
      Navigator.pop(context, 'actualizar');
    } else {
      mostrarMensaje(context, 'Error al guardar los cambios.');
    }

    setState(() => _guardando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Editar Cliente'),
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
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Campo obligatorio'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: direccionController,
                      decoration: inputDeco('Dirección', Icons.home),
                      validator:
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Campo obligatorio'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: telefonoController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: inputDeco('Teléfono', Icons.phone).copyWith(
                        helperText: 'Exactamente 10 dígitos',
                        counterText: '',
                      ),
                      validator: (v) {
                        final digits =
                            v?.trim().replaceAll(RegExp(r'\D'), '') ?? '';
                        if (digits.length != 10)
                          return 'Número de teléfono inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: montoPrestadoController,
                      keyboardType: TextInputType.number,
                      decoration: inputDeco(
                        'Monto Prestado',
                        Icons.attach_money,
                      ),
                      validator: (v) {
                        final monto = double.tryParse(v ?? '');
                        if (monto == null || monto < 0) return 'Monto inválido';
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
                      ),
                      validator: (v) {
                        final val = int.tryParse(v ?? '');
                        if (val == null || val < 0) return 'Número inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cuotasPagadasController,
                      keyboardType: TextInputType.number,
                      decoration: inputDeco(
                        'Cuotas Pagadas',
                        Icons.check_circle_outline,
                      ),
                      validator: (v) {
                        final val = int.tryParse(v ?? '');
                        if (val == null || val < 0) return 'Número inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cuotasRestantesController,
                      keyboardType: TextInputType.number,
                      decoration: inputDeco(
                        'Cuotas Restantes',
                        Icons.timelapse,
                      ),
                      validator: (v) {
                        final val = int.tryParse(v ?? '');
                        if (val == null || val < 0) return 'Número inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: estadoPrestamoController,
                      decoration: inputDeco('Estado del Préstamo', Icons.info),
                      readOnly: true,
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _guardando ? null : _guardarCambios,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDAA520),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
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
                                : const Text('Guardar Cambios'),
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
