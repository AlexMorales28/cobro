import 'package:flutter/material.dart';
import 'package:servicio_cobro/screens/asignar_clientes_screen.dart';
import 'package:servicio_cobro/screens/reasignar_clientes_screen.dart';
import 'package:servicio_cobro/widgets/cobrador_card.dart';

// Debes registrar este RouteObserver global en main.dart
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class AsignarClientesACobradorScreen extends StatefulWidget {
  const AsignarClientesACobradorScreen({super.key});

  @override
  State<AsignarClientesACobradorScreen> createState() => _AsignarClientesACobradorScreenState();
}

class _AsignarClientesACobradorScreenState extends State<AsignarClientesACobradorScreen> with RouteAware {
  String busqueda = '';
  Key _streamKey = UniqueKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Se llama cuando se vuelve desde otra pantalla
    _recargar();
  }

  void _mostrarOpciones(String id, String nombre) async {
    final opcion = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('¿Qué deseas hacer con "$nombre"?'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'asignar'),
            child: const Text('Asignar nuevos clientes'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'reasignar'),
            child: const Text('Reasignar clientes desde otro cobrador'),
          ),
        ],
      ),
    );

    if (opcion == 'asignar') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AsignarClientesScreen(
            cobradorId: id,
            cobradorNombre: nombre,
          ),
        ),
      );
    } else if (opcion == 'reasignar') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReasignarClientesScreen(
            nuevoCobradorId: id,
            nuevoCobradorNombre: nombre,
          ),
        ),
      );
    }
  }

  void _recargar() {
    setState(() {
      _streamKey = UniqueKey(); // fuerza a reconstruir el StreamBuilder
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        title: const Text('Asignar Clientes a Cobrador'),
        backgroundColor: const Color(0xFFDAA520),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar cobrador por nombre...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (valor) => setState(() => busqueda = valor.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: CobradorStreamBuilder(
              key: _streamKey,
              filtroNombre: busqueda,
              onSeleccionar: _mostrarOpciones,
              mostrarCantidadClientes: true,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _recargar,
        backgroundColor: const Color(0xFFDAA520),
        child: const Icon(Icons.refresh),
        tooltip: 'Refrescar lista',
      ),
    );
  }
}
