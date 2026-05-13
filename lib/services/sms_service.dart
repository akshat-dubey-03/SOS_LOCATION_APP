import 'package:flutter/services.dart';

class SmsService {
  static const _channel = MethodChannel('com.akshat.sos/sms');

  /// Send SMS directly without opening any app.
  /// Phone number should include country code (e.g., "+919876543210")
  Future<bool> sendSMS({
    required String phoneNumber,
    required double latitude,
    required double longitude,
  }) async {
    final String mapsLink = 'https://maps.google.com/?q=$latitude,$longitude';
    final String message =
        'SOS! I need help! My current location: $mapsLink';

    // Ensure phone number has + prefix for international format
    final String formattedNumber = phoneNumber.startsWith('+')
        ? phoneNumber
        : '+$phoneNumber';

    try {
      final result = await _channel.invokeMethod('sendSMS', {
        'phoneNumber': formattedNumber,
        'message': message,
      });
      return result == true;
    } on PlatformException catch (e) {
      throw SmsException(e.message ?? 'Failed to send SMS');
    }
  }

  /// Request SMS permission upfront
  Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod('requestSMSPermission');
      return result == true;
    } catch (_) {
      return false;
    }
  }
}

class SmsException implements Exception {
  final String message;
  SmsException(this.message);

  @override
  String toString() => message;
}
