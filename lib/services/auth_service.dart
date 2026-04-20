import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Inicio de sesión con email y contraseña
  Future<UserCredential?> login(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "Error desconocido al iniciar sesión";
    }
  }

  // Inicio de sesión con Google
  Future<User?> loginConGoogle() async {
  final GoogleSignInAccount? cuentaGoogle = await GoogleSignIn().signIn();
  if (cuentaGoogle == null) return null;

  final GoogleSignInAuthentication authGoogle = await cuentaGoogle.authentication;

  final credential = GoogleAuthProvider.credential(
    accessToken: authGoogle.accessToken,
    idToken: authGoogle.idToken,
  );

  final resultado = await _auth.signInWithCredential(credential);
  final user = resultado.user;

  // 🔽 Crear en Firestore si no existe
  if (user != null) {
    final usuarioDoc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    if (!usuarioDoc.exists) {
      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).set({
        'nombre': user.displayName ?? 'Sin nombre',
        'email': user.email ?? '',
        'rol': 'Cobrador',
        'authTipo': 'google',
      });
    }
  }

  return user;
}


  // Cerrar sesión (normal y Google)
  Future<void> logout() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  // Usuario actualmente logueado
  User? get usuarioActual {
    return _auth.currentUser;
  }
}
