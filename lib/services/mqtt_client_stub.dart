import 'package:mqtt_client/mqtt_client.dart';

MqttClient createMQTTClient(String broker, String clientId) {
  throw UnsupportedError('Cannot create MQTT client without platform-specific implementations.');
}
