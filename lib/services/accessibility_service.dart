import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';

class AccessibilityService {
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  /// Initialize TTS engine settings
  Future<void> init() async {
    if (_isInitialized) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _isInitialized = true;
  }

  /// Speak a message aloud for the visually impaired user
  Future<void> speak(String message) async {
    await init();
    await _tts.speak(message);
  }

  /// Vibrate the phone to give haptic feedback
  Future<void> vibrate({int duration = 500}) async {
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: duration);
    }
  }

  /// Double vibration pattern for confirmation
  Future<void> vibrateConfirmation() async {
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(pattern: [0, 200, 100, 300]);
    }
  }

  /// Provide full SOS feedback: vibrate + speak
  Future<void> sosTriggered() async {
    await vibrate(duration: 300);
    await speak('Getting your location. Please wait.');
  }

  /// Confirm location was sent
  Future<void> sosSuccess() async {
    await vibrateConfirmation();
    await speak('Location sent successfully. Help is on the way.');
  }

  /// Report an error
  Future<void> sosError(String error) async {
    await vibrate(duration: 100);
    await speak('Error. $error');
  }

  void dispose() {
    _tts.stop();
  }
}
