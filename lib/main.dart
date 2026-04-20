import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:servicio_cobro/screens/login_screen.dart';
import 'package:servicio_cobro/screens/admin_home_screen.dart';
import 'package:servicio_cobro/screens/cobrador_home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/date_symbol_data_local.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Inicializar formato de fechas para español Colombia
  await initializeDateFormatting('es_CO', null);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const ServicioCobroApp());
}

class ServicioCobroApp extends StatefulWidget {
  const ServicioCobroApp({super.key});

  @override
  State<ServicioCobroApp> createState() => _ServicioCobroAppState();
}

class _ServicioCobroAppState extends State<ServicioCobroApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      FirebaseAuth.instance.signOut(); // 🔐 Cerrar sesión al cerrar la app
    }
  }

  Future<Widget> determinarPantallaInicial() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
      final rol = doc.data()?['rol'];

      if (rol == 'Administrador') {
        return const AdminHomeScreen();
      } else if (rol == 'Cobrador') {
        return const CobradorHomeScreen();
      }
    }
    return const LoginScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Servicio de Cobro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.orange),
      home: FutureBuilder<Widget>(
        future: determinarPantallaInicial(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasData) {
            return snapshot.data!;
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
} 