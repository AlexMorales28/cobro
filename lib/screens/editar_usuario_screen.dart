import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/utils/ui_helpers.dart';

class EditarUsuarioScreen extends StatefulWidget {
  final String usuarioId;
  final String nombreActual;
  final String correoActual;
  final String authTipo; // ✅ nuevo parámetro

  const EditarUsuarioScreen({
    super.key,
    required this.usuarioId,
    required this.nombreActual,
    required this.correoActual,
    required this.authTipo,
  });

  @override
  State<EditarUsuarioScreen> createState() => _EditarUsuarioScreenState();
}

class _EditarUsuarioScreenState extends State<EditarUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nombreController;
  late TextEditingController correoController;
  final TextEditingController confirmarCorreoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmarPasswordController = TextEditingController();

  bool _guardando = false;

  bool get esGoogle => widget.authTipo == 'google'; // ✅ determina si es cuenta Google

  @override
  void initState() {
    super.initState();
    nombreController = TextEditingController(text: widget.nombreActual);
    correoController = TextEditingController(text: widget.correoActual);
    confirmarCorreoController.text = widget.correoActual;
  }

  @override
  void dispose() {
    nombreController.dispose();
    correoController.dispose();
    confirmarCorreoController.dispose();
    passwordController.dispose();
    confirmarPasswordController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final nuevoCorreo = correoController.text.trim();
      final confirmarCorreo = confirmarCorreoController.text.trim();
      final nuevaPassword = passwordController.text.trim();
      final confirmarPassword = confirmarPasswordController.text.trim();
      final nuevoNombre = nombreController.text.trim();

      if (!esGoogle) {
        if (nuevoCorreo != confirmarCorreo) {
          mostrarMensaje(context, 'Los correos no coinciden');
          setState(() => _guardando = false);
          return;
        }

        if (nuevaPassword != confirmarPassword) {
          mostrarMensaje(context, 'Las contraseñas no coinciden');
          setState(() => _guardando = false);
          return;
        }
      }

      final user = FirebaseAuth.instance.currentUser;
      final quiereCambiarCorreo = nuevoCorreo != widget.correoActual;
      final quiereCambiarPassword = nuevaPassword.isNotEmpty;

      if (!esGoogle &&
          user != null &&
          user.uid == widget.usuarioId &&
          (quiereCambiarCorreo || quiereCambiarPassword)) {
        final passOK = await _pedirYValidarPassword();
        if (!passOK) {
          setState(() => _guardando = false);
          return;
        }
        if (quiereCambiarCorreo) {
          await user.updateEmail(nuevoCorreo);
        }
        if (quiereCambiarPassword) {
          await user.updatePassword(nuevaPassword);
        }
      }

      await FirebaseFirestore.instance.collection('usuarios').doc(widget.usuarioId).update({
        'nombre': nuevoNombre,
        'email': nuevoCorreo,
      });

      if (mounted) Navigator.pop(context, 'actualizar');
    } catch (e) {
      mostrarMensaje(context, 'Error: ${e.toString()}');
    }

    setState(() => _guardando = false);
  }

  Future<bool> _reauthenticate(String password) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) return false;

      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(cred);
      return true;
    } catch (_) {
      mostrarMensaje(context, 'Contraseña actual incorrecta');
      return false;
    }
  }

  Future<bool> _pedirYValidarPassword() async {
    final TextEditingController actualPasswordController = TextEditingController();
    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Verificación requerida'),
        content: TextFormField(
          controller: actualPasswordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Contraseña actual'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final validado = await _reauthenticate(actualPasswordController.text.trim());
              Navigator.pop(context, validado);
            },
            child: const Text('Validar'),
          ),
        ],
      ),
    );
    return resultado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Editar Usuario'),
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
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
                        if (value.trim().length < 3) return 'Nombre muy corto';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: correoController,
                      enabled: !esGoogle,
                      keyboardType: TextInputType.emailAddress,
                      decoration: inputDeco('Nuevo correo', Icons.email),
                      validator: (value) {
                        if (!esGoogle && (value == null || value.trim().isEmpty)) return 'Campo obligatorio';
                        if (!esGoogle) {
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value!.trim())) return 'Correo no válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: confirmarCorreoController,
                      enabled: !esGoogle,
                      keyboardType: TextInputType.emailAddress,
                      decoration: inputDeco('Confirmar correo', Icons.mark_email_read_outlined),
                      validator: (value) {
                        if (!esGoogle && (value == null || value.trim().isEmpty)) return 'Campo obligatorio';
                        if (!esGoogle && value!.trim() != correoController.text.trim()) return 'Los correos no coinciden';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      enabled: !esGoogle,
                      decoration: inputDeco('Nueva contraseña', Icons.lock),
                      validator: (value) {
                        if (!esGoogle && (value == null || value.trim().isEmpty)) return 'Campo obligatorio';
                        if (!esGoogle && value!.length < 6) return 'Contraseña muy corta';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: confirmarPasswordController,
                      obscureText: true,
                      enabled: !esGoogle,
                      decoration: inputDeco('Confirmar contraseña', Icons.lock_outline),
                      validator: (value) {
                        if (!esGoogle && (value == null || value.trim().isEmpty)) return 'Campo obligatorio';
                        if (!esGoogle && value!.trim() != passwordController.text.trim()) return 'Las contraseñas no coinciden';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDAA520),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _guardando ? null : _guardarCambios,
                        child: _guardando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
