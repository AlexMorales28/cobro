import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/utils/ui_helpers.dart';

class CrearUsuarioScreen extends StatefulWidget {
  const CrearUsuarioScreen({super.key});

  @override
  State<CrearUsuarioScreen> createState() => _CrearUsuarioScreenState();
}

class _CrearUsuarioScreenState extends State<CrearUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController correoController = TextEditingController();
  final TextEditingController confirmarCorreoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmarPasswordController = TextEditingController();

  String rolSeleccionado = 'Cobrador';
  bool _creando = false;

  Future<void> _crearUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _creando = true);

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: correoController.text.trim(),
        password: passwordController.text.trim(),
      );

      await cred.user?.sendEmailVerification();

      await FirebaseFirestore.instance.collection('usuarios').doc(cred.user!.uid).set({
        'nombre': nombreController.text.trim(),
        'email': correoController.text.trim(),
        'rol': rolSeleccionado,
        'authTipo': 'local', // ← Aquí está lo nuevo
        'activo': true,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario creado. Verifica el correo.')),
        );
        Navigator.pop(context, 'actualizar');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }

    setState(() => _creando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Crear Usuario'),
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
                      decoration: inputDeco('Nombre', Icons.person).copyWith(
                        helperText: 'Debe tener al menos 3 caracteres',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
                        if (value.trim().length < 3) return 'Nombre muy corto';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: correoController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: inputDeco('Correo electrónico', Icons.email),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
                        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                        if (!emailRegex.hasMatch(value.trim())) return 'Correo no válido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: confirmarCorreoController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: inputDeco('Confirmar correo', Icons.email_outlined),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Confirma el correo';
                        if (value.trim() != correoController.text.trim()) return 'Los correos no coinciden';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: inputDeco('Contraseña', Icons.lock),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
                        if (value.trim().length < 6) return 'Contraseña muy corta';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: confirmarPasswordController,
                      obscureText: true,
                      decoration: inputDeco('Confirmar contraseña', Icons.lock_outline),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Confirma la contraseña';
                        if (value.trim() != passwordController.text.trim()) return 'Las contraseñas no coinciden';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: rolSeleccionado,
                      decoration: inputDeco('Rol', Icons.badge),
                      items: const [
                        DropdownMenuItem(value: 'Cobrador', child: Text('Cobrador')),
                        DropdownMenuItem(value: 'Administrador', child: Text('Administrador')),
                      ],
                      onChanged: (valor) => setState(() => rolSeleccionado = valor ?? rolSeleccionado),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _creando ? null : _crearUsuario,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDAA520),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _creando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text('Crear Usuario'),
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
