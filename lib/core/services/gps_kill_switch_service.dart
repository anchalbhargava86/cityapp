import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// Phase 3 — GPS Kill Switch Service
///
/// Communicates with GPS devices (Concox / Jimi IoT / Teltonika) via MQTT.
/// Each vehicle has a unique MQTT topic. Owner can:
///   - Send kill switch command (disable engine relay)
///   - Receive tamper alerts (wire cut / case opened)
///   - Set and monitor geofence rules
///
/// Device specs from PRD:
///   - GSM + GPS, 4G primary + 2G SMS fallback
///   - Onboard rule engine for offline geofence auto-kill
///   - 4-8hr backup battery with immediate tamper alert
class GpsKillSwitchService {
  MqttServerClient? _client;
  final Map<String, StreamController<GpsEvent>> _eventControllers = {};
  bool _isConnected = false;

  // ── Connection ───────────────────────────────────────────────────────────

  Future<void> connect() async {
    final brokerUrl = dotenv.env['MQTT_BROKER_URL'] ?? '';
    final port = int.tryParse(dotenv.env['MQTT_BROKER_PORT'] ?? '1883') ?? 1883;
    final username = dotenv.env['MQTT_USERNAME'];
    final password = dotenv.env['MQTT_PASSWORD'];

    _client = MqttServerClient(brokerUrl, 'cityapp_${DateTime.now().millisecondsSinceEpoch}')
      ..port = port
      ..keepAlivePeriod = 60
      ..onDisconnected = _onDisconnected
      ..onConnected = _onConnected
      ..logging(on: false);

    final connMessage = MqttConnectMessage()
        .withClientIdentifier('cityapp_flutter')
        .authenticateAs(username ?? '', password ?? '')
        .startClean();

    _client!.connectionMessage = connMessage;

    try {
      await _client!.connect();
      _listenToMessages();
    } catch (e) {
      _client!.disconnect();
      rethrow;
    }
  }

  void _onConnected() => _isConnected = true;
  void _onDisconnected() {
    _isConnected = false;
    // Auto-reconnect after 5 seconds
    Future.delayed(const Duration(seconds: 5), () => connect());
  }

  // ── Kill Switch Commands ─────────────────────────────────────────────────

  /// Send engine cut command to a specific GPS device.
  /// Topic pattern: cityapp/vehicles/{deviceId}/command
  Future<void> sendKillCommand(String deviceId) async {
    await _publish(
      topic: 'cityapp/vehicles/$deviceId/command',
      payload: jsonEncode({'cmd': 'ENGINE_CUT', 'timestamp': DateTime.now().toIso8601String()}),
    );
  }

  /// Restore engine after kill (owner re-enables remotely).
  Future<void> sendRestoreCommand(String deviceId) async {
    await _publish(
      topic: 'cityapp/vehicles/$deviceId/command',
      payload: jsonEncode({'cmd': 'ENGINE_RESTORE', 'timestamp': DateTime.now().toIso8601String()}),
    );
  }

  // ── Geofence ─────────────────────────────────────────────────────────────

  /// Set geofence on device. Device's onboard rule engine handles
  /// auto-kill if vehicle exits zone — works without live connection.
  Future<void> setGeofence({
    required String deviceId,
    required double centerLat,
    required double centerLng,
    required double radiusMeters,
  }) async {
    await _publish(
      topic: 'cityapp/vehicles/$deviceId/command',
      payload: jsonEncode({
        'cmd': 'SET_GEOFENCE',
        'lat': centerLat,
        'lng': centerLng,
        'radius': radiusMeters,
        'action': 'ENGINE_CUT', // Execute on breach
      }),
    );
  }

  // ── Event Stream ─────────────────────────────────────────────────────────

  /// Subscribe to all events for a vehicle (tamper, geofence breach, location).
  Stream<GpsEvent> vehicleEventStream(String deviceId) {
    if (!_eventControllers.containsKey(deviceId)) {
      _eventControllers[deviceId] = StreamController<GpsEvent>.broadcast();
      _subscribeToVehicle(deviceId);
    }
    return _eventControllers[deviceId]!.stream;
  }

  void _subscribeToVehicle(String deviceId) {
    if (!_isConnected || _client == null) return;
    _client!.subscribe('cityapp/vehicles/$deviceId/events', MqttQos.atLeastOnce);
  }

  void _listenToMessages() {
    _client!.updates?.listen((List<MqttReceivedMessage<MqttMessage>> messages) {
      for (final message in messages) {
        final topic = message.topic;
        final payload = MqttPublishPayload.bytesToStringAsString(
          (message.payload as MqttPublishMessage).payload.message,
        );

        // Extract deviceId from topic: cityapp/vehicles/{deviceId}/events
        final parts = topic.split('/');
        if (parts.length >= 4 && parts[2].isNotEmpty) {
          final deviceId = parts[2];
          final data = jsonDecode(payload) as Map<String, dynamic>;
          final event = GpsEvent.fromMap(deviceId, data);

          _eventControllers[deviceId]?.add(event);
        }
      }
    });
  }

  Future<void> _publish({required String topic, required String payload}) async {
    if (!_isConnected || _client == null) throw Exception('MQTT not connected');

    final builder = MqttClientPayloadBuilder();
    builder.addString(payload);
    _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  void dispose() {
    _client?.disconnect();
    for (final controller in _eventControllers.values) {
      controller.close();
    }
  }
}

// ── GPS Event Model ──────────────────────────────────────────────────────────

enum GpsEventType { location, tamperAlert, geofenceBreach, engineCut, engineRestored, lowBattery }

class GpsEvent {
  final String deviceId;
  final GpsEventType type;
  final double? lat;
  final double? lng;
  final String? message;
  final DateTime timestamp;

  const GpsEvent({
    required this.deviceId,
    required this.type,
    this.lat,
    this.lng,
    this.message,
    required this.timestamp,
  });

  factory GpsEvent.fromMap(String deviceId, Map<String, dynamic> data) {
    return GpsEvent(
      deviceId: deviceId,
      type: GpsEventType.values.byName(data['type'] ?? 'location'),
      lat: (data['lat'] as num?)?.toDouble(),
      lng: (data['lng'] as num?)?.toDouble(),
      message: data['message'],
      timestamp: DateTime.tryParse(data['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}
