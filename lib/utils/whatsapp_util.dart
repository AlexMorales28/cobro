import 'package:url_launcher/url_launcher.dart';

class WhatsAppUtil {
  static Future<bool> enviarReporteAveria({
    required String nombre,
    required String ubicacion,
    required String descripcion,
  }) async {
    final mensaje = Uri.encodeComponent(
      '🚨 *Reporte de Avería de Vehículo*\n\n'
      '👤 Cobrador: $nombre\n'
      '📍 Ubicación: $ubicacion\n'
      '🛠️ Descripción del daño: $descripcion\n'
      '\nEnviado desde la app de servicio de cobro.',
    );

    final whatsappUrl = Uri.parse('https://wa.me/573226884813?text=$mensaje');

    if (await canLaunchUrl(whatsappUrl)) {
      return await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }

    return false;
  }
}
