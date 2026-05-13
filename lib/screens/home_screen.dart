import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';
import '../services/accessibility_service.dart';
import '../widgets/sos_button.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  final SmsService _smsService = SmsService();
  final AccessibilityService _accessibilityService = AccessibilityService();
  final MapController _mapController = MapController();

  // Volume button SOS trigger
  static const _volumeChannel = MethodChannel('com.akshat.sos/volume_button');
  Timer? _volumeHoldTimer;
  bool _volumeHeld = false;

  Position? _currentPosition;
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;
  StreamSubscription<Position>? _locationSubscription;

  @override
  void initState() {
    super.initState();
    _initializeApp();
    _setupVolumeButtonListener();
  }

  /// Listen for volume-up press/release from native Android
  void _setupVolumeButtonListener() {
    _volumeChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'volumeUpPressed':
          if (!_volumeHeld && !_isSending) {
            _volumeHeld = true;
            // Start 2-second hold timer
            _volumeHoldTimer = Timer(const Duration(seconds: 2), () {
              // Long press confirmed — trigger SOS
              _accessibilityService.speak('Volume button held. Sending SOS.');
              _handleSOS();
              _volumeHeld = false;
            });
          }
          break;
        case 'volumeUpReleased':
          // Released before 2 seconds — cancel
          if (_volumeHeld) {
            _volumeHoldTimer?.cancel();
            _volumeHeld = false;
          }
          break;
      }
    });
  }

  Future<void> _initializeApp() async {
    await _accessibilityService.init();
    await _smsService.requestPermission();
    await _fetchLocation();
    _startLocationStream();
    _accessibilityService.speak(
      'SOS Location App ready. Tap the large red button or hold volume up for 2 seconds to send your location.',
    );
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await _locationService.getCurrentLocation();
      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });
      _moveMapToPosition(position);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
      _accessibilityService.sosError(e.toString());
    }
  }

  void _startLocationStream() {
    _locationSubscription = _locationService.getLocationStream().listen(
      (position) {
        setState(() {
          _currentPosition = position;
        });
        _moveMapToPosition(position);
      },
      onError: (e) {
        setState(() {
          _errorMessage = e.toString();
        });
      },
    );
  }

  void _moveMapToPosition(Position position) {
    try {
      _mapController.move(
        LatLng(position.latitude, position.longitude),
        16.0,
      );
    } catch (_) {
      // Map not ready yet
    }
  }

  Future<void> _handleSOS() async {
    if (_isSending) return;

    setState(() => _isSending = true);

    // 1. Vibrate + speak feedback
    await _accessibilityService.sosTriggered();

    // 2. Get fresh location
    try {
      final position = await _locationService.getCurrentLocation();
      setState(() => _currentPosition = position);

      // 3. Get saved phone number
      final prefs = await SharedPreferences.getInstance();
      final phoneNumber = prefs.getString('emergency_contact') ?? '';

      if (phoneNumber.isEmpty) {
        await _accessibilityService.sosError(
          'No emergency contact set. Please go to settings first.',
        );
        setState(() => _isSending = false);
        if (mounted) {
          _showSetContactDialog();
        }
        return;
      }

      // 4. Send SMS directly (no app opens, fully automatic)
      await _smsService.sendSMS(
        phoneNumber: phoneNumber,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      // 5. Confirm success
      await _accessibilityService.sosSuccess();
    } catch (e) {
      await _accessibilityService.sosError(e.toString());
    }

    setState(() => _isSending = false);
  }

  void _showSetContactDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _volumeHoldTimer?.cancel();
    _accessibilityService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        title: const Text(
          'SOS Location',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 28),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Map section (top 55%)
          Expanded(
            flex: 55,
            child: _buildMap(),
          ),

          // Location info bar
          _buildLocationInfo(),

          // SOS Button (bottom 45%)
          Expanded(
            flex: 45,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0A0E21), Color(0xFF16213E)],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SOSButton(
                    onPressed: _handleSOS,
                    isLoading: _isSending,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSending
                        ? 'Sending your location...'
                        : 'Tap button or hold Volume Up for 2s',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    if (_isLoading && _currentPosition == null) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE53935)),
              ),
              SizedBox(height: 16),
              Text(
                'Getting your location...',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null && _currentPosition == null) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_off, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _fetchLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                  ),
                  child: const Text('Retry',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentLatLng = LatLng(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: currentLatLng,
        initialZoom: 16.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.akshat.sos.sos_location_app',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: currentLatLng,
              width: 60,
              height: 60,
              child: const _LocationMarker(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _currentPosition != null ? Colors.greenAccent : Colors.red,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (_currentPosition != null
                          ? Colors.greenAccent
                          : Colors.red)
                      .withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _currentPosition != null
                  ? '${_currentPosition!.latitude.toStringAsFixed(5)}, ${_currentPosition!.longitude.toStringAsFixed(5)}'
                  : 'Location unavailable',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontFamily: 'monospace',
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white70),
            onPressed: _fetchLocation,
            tooltip: 'Refresh location',
          ),
        ],
      ),
    );
  }
}

class _LocationMarker extends StatelessWidget {
  const _LocationMarker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer pulse circle
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE53935).withValues(alpha: 0.2),
          ),
        ),
        // Inner circle
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE53935),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE53935).withValues(alpha: 0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
