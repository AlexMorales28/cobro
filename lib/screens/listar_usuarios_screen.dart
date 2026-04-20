import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicio_cobro/screens/crear_usuario_screen.dart';
import 'package:servicio_cobro/screens/editar_usuario_screen.dart';
import 'package:servicio_cobro/screens/estadisticas_cobrador_screen.dart';

class ListarUsuariosScreen extends StatefulWidget {
  const ListarUsuariosScreen({super.key});

  @override
  State<ListarUsuariosScreen> createState() => _ListarUsuariosScreenState();
}

class _ListarUsuariosScreenState extends State<ListarUsuariosScreen> {
  String busqueda = '';

  Future<void> _confirmarEliminarUsuario(String usuarioId, String rol) async {
    // Si es cobrador, primero verificamos si tiene clientes asignados
    if (rol.toLowerCase() == 'cobrador') {
      final clientes = await FirebaseFirestore.instance
          .collection('clientes')
          .where('cobradorId', isEqualTo: usuarioId)
          .limit(1)
          .get();

      if (clientes.docs.isNotEmpty) {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Clientes asignados'),
            content: const Text(
              'Este cobrador tiene clientes asignados. Debes reasignarlos antes de eliminarlo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
        return;
      }
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar Usuario?'),
        content: const Text(
          '¿Seguro que deseas eliminar este usuario? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuarioId)
          .delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario eliminado correctamente')),
        );
        setState(() {});
      }
    }
  }

  Future<void> _toggleActivo(String id, bool estadoActual) async {
    await FirebaseFirestore.instance.collection('usuarios').doc(id).update({
      'activo': !estadoActual,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Lista de Usuarios'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar usuario por nombre...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (valor) {
                setState(() {
                  busqueda = valor.trim().toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('usuarios').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                final filtrados = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final nombre = (data['nombre'] ?? '').toString().toLowerCase();
                  return nombre.contains(busqueda);
                }).toList();

                if (filtrados.isEmpty) {
                  return const Center(
                    child: Text('No hay usuarios disponibles.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    final usuario = filtrados[index];
                    final data = usuario.data() as Map<String, dynamic>;
                    final nombre = (data['nombre'] ?? 'Sin nombre').toString();
                    final correo = (data['email'] ?? 'Sin correo').toString();
                    final rol = (data['rol'] ?? 'Sin rol').toString();
                    final authTipo = (data['authTipo'] ?? 'local').toString();
                    final activo = data['activo'] != false;
                    final isGoogle = authTipo == 'google';

                    return Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: isGoogle
                              ? Colors.blueAccent
                              : const Color(0xFFDAA520),
                          child: Icon(
                            isGoogle
                                ? Icons.account_circle_outlined
                                : Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$correo\nRol: $rol'),
                            const SizedBox(height: 4),
                            Text(
                              activo ? 'Activo' : 'Inactivo',
                              style: TextStyle(
                                color: activo ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                isGoogle ? 'Google' : 'Local',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isGoogle ? Colors.blue : Colors.brown,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'editar') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditarUsuarioScreen(
                                        usuarioId: usuario.id,
                                        nombreActual: nombre,
                                        correoActual: correo,
                                        authTipo: authTipo,
                                      ),
                                    ),
                                  ).then((resultado) {
                                    if (resultado == 'actualizar') {
                                      setState(() {});
                                    }
                                  });
                                } else if (value == 'eliminar') {
                                  _confirmarEliminarUsuario(usuario.id, rol);
                                } else if (value == 'estado') {
                                  _toggleActivo(usuario.id, activo);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'editar',
                                  child: Text('Editar'),
                                ),
                                PopupMenuItem(
                                  value: 'estado',
                                  child: Text(activo ? 'Desactivar' : 'Activar'),
                                ),
                                const PopupMenuItem(
                                  value: 'eliminar',
                                  child: Text('Eliminar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        onTap: rol.toLowerCase() == 'cobrador'
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EstadisticasCobradorScreen(
                                      cobradorId: usuario.id,
                                      cobradorNombre: nombre,
                                      cobradorCorreo: correo,
                                    ),
                                  ),
                                );
                              }
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CrearUsuarioScreen()),
          );
          if (resultado == 'actualizar') {
            setState(() {});
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo usuario'),
        backgroundColor: const Color(0xFFDAA520),
      ),
    );
  }
}