import 'package:intl/intl.dart';

String formatearMoneda(double valor) {
  final formato = NumberFormat('#,##0', 'es_CO'); // sin símbolo
  return '\$${formato.format(valor)}'; // símbolo manualmente al frente
}
