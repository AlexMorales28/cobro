import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UsuarioService {
  /// Crea un nuevo usuario con FirebaseAuth y lo guarda en Firestore
  static Future<bool> crearUsuario({
    required String nombre,
    required String correo,
    required String password,
    required String rol,
  }) async {
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: correo,
        password: password,
      );

      await FirebaseFirestore.instance.collection('usuarios').doc(cred.user!.uid).set({
        'nombre': nombre,
        'email': correo,
        'rol': rol,
      });

      return true;
    } catch (_) {
      return false;
    }
  }

  /// Actualiza el nombre y correo de un usuario por su ID
  static Future<bool> editarUsuario({
    required String id,
    required String nombre,
    required String correo,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('usuarios').doc(id).update({
        'nombre': nombre.trim(),
        'email': correo.trim(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Obtiene en tiempo real los usuarios con rol Cobrador
  static Stream<List<Map<String, dynamic>>> obtenerCobradoresStream() {
    return FirebaseFirestore.instance
        .collection("usuarios")
        .where("rol", isEqualTo: "Cobrador")
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                'id': doc.id,
                'nombre': data['nombre'] ?? 'Sin nombre',
                'email': data['email'] ?? 'Sin correo',
              };
            }).toList());
  }

  /// Filtra cobradores por nombre
  static List<Map<String, dynamic>> filtrarPorNombre(List<Map<String, dynamic>> cobradores, String filtro) {
    return cobradores.where((c) {
      final nombre = c['nombre'].toString().toLowerCase();
      return nombre.contains(filtro);
    }).toList();
  }
}
