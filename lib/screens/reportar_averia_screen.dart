import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:servicio_cobro/utils/whatsapp_util.dart';

class ReportarAveriaScreen extends StatefulWidget {
  const ReportarAveriaScreen({super.key});

  @override
  State<ReportarAveriaScreen> createState() => _ReportarAveriaScreenState();
}

class _ReportarAveriaScreenState extends State<ReportarAveriaScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController descripcionController = TextEditingController();
  final TextEditingController ubicacionController = TextEditingController();
  final TextEditingController nombreCobradorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarNombreUsuario();
  }

  Future<void> _cargarNombreUsuario() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
      final nombre = doc.data()?['nombre'] ?? '';
      setState(() {
        nombreCobradorController.text = nombre;
      });
    }
  }

  Future<void> _enviarWhatsApp() async {
    if (!_formKey.currentState!.validate()) return;

    final descripcion = descripcionController.text.trim();
    final ubicacion = ubicacionController.text.trim();
    final nombre = nombreCobradorController.text.trim();

    final enviado = await WhatsAppUtil.enviarReporteAveria(
      nombre: nombre,
      ubicacion: ubicacion,
      descripcion: descripcion,
    );

    if (!enviado && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir WhatsApp.')),
      );
    }
  }

  Widget _campoForm({
    required String label,
    required IconData icono,
    required TextEditingController controller,
    required String? Function(String?) validator,
    int maxLines = 1,
    bool enabled = true,
    String? helper,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          prefixIcon: Icon(icono),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Reportar Avería'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          CircleAvatar(
                            backgroundColor: Color(0xFFDAA520),
                            child: Icon(Icons.build, color: Colors.white),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Formulario de avería',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      _campoForm(
                        label: 'Nombre del cobrador',
                        icono: Icons.person,
                        controller: nombreCobradorController,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Campo obligatorio' : null,
                        enabled: false,
                      ),
                      _campoForm(
                        label: 'Ubicación',
                        icono: Icons.location_on,
                        controller: ubicacionController,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Campo obligatorio' : null,
                        helper: 'Ej: Calle, barrio o punto de referencia',
                      ),
                      _campoForm(
                        label: 'Descripción del daño',
                        icono: Icons.report_problem,
                        controller: descripcionController,
                        maxLines: 4,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Campo obligatorio';
                          if (v.trim().length < 10) return 'Descripción muy corta';
                          return null;
                        },
                        helper: 'Describe brevemente el problema encontrado',
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _enviarWhatsApp,
                          icon: const Icon(Icons.send),
                          label: const Text('Enviar a WhatsApp'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
