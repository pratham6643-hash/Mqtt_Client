import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'mqtt_client_wrapper.dart';

class MQTTService {
  late MqttClient client;
  StreamSubscription? _subscription;

  static const String publishTopic = "iot_display/display_to_application";

  static const String subscribeTopic = "iot_display/application_to_display";

  Future<bool> connect({
    required String broker,
    required int port,
    required String clientId,
  }) async {
    String brokerUrl = broker;
    if (kIsWeb) {
      if (!brokerUrl.startsWith('ws://') && !brokerUrl.startsWith('wss://')) {
        brokerUrl = 'ws://$brokerUrl';
      }
    }

    client = createMQTTClient(brokerUrl, clientId);

    client.port = port;
    client.keepAlivePeriod = 20;
    client.autoReconnect = false;

    client.logging(on: false);

    client.onConnected = () {
      print("Connected");
    };

    client.onDisconnected = () {
      print("Disconnected");
    };

    client.onSubscribed = (topic) {
      print("Subscribed : $topic");
    };

    try {
      await client.connect();
    } catch (e) {
      print(e);
      client.disconnect();
      return false;
    }

    if (client.connectionStatus!.state == MqttConnectionState.connected) {
      client.subscribe(subscribeTopic, MqttQos.atLeastOnce);

      return true;
    }

    return false;
  }

  void disconnect() {
    cancelListen();
    client.disconnect();
  }

  void publish(String message) {
    final builder = MqttClientPayloadBuilder();

    builder.addString(message);

    print("Publishing...");
    print("Topic: $publishTopic");
    print("Message: $message");

    client.publishMessage(publishTopic, MqttQos.atLeastOnce, builder.payload!);

    print("Publish Success");
  }

  void listen(Function(String message) onMessage) {
    _subscription?.cancel();
    _subscription = client.updates!.listen((events) {
      final recMess = events.first.payload as MqttPublishMessage;

      final msg = MqttPublishPayload.bytesToStringAsString(
        recMess.payload.message,
      );

      onMessage(msg);
    });
  }

  void cancelListen() {
    _subscription?.cancel();
    _subscription = null;
  }
}
