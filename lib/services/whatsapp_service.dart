import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  /// Sends a WhatsApp message with the user's location to the given phone number.
  /// Phone number should include country code (e.g., "919876543210")
  Future<bool> sendLocation({
    required String phoneNumber,
    required double latitude,
    required double longitude,
  }) async {
    final String mapsLink = 'https://maps.google.com/?q=$latitude,$longitude';
    final String message =
        '🆘 I need help! Here is my current location:\n$mapsLink';

    final String encodedMessage = Uri.encodeComponent(message);
    final String whatsappUrl =
        'https://wa.me/$phoneNumber?text=$encodedMessage';

    final Uri uri = Uri.parse(whatsappUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    } else {
      throw WhatsAppException('Could not open WhatsApp. Is it installed?');
    }
  }
}

class WhatsAppException implements Exception {
  final String message;
  WhatsAppException(this.message);

  @override
  String toString() => message;
}
