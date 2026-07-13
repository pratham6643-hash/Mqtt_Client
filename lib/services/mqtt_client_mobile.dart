import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

MqttClient createMQTTClient(String broker, String clientId) {
  return MqttServerClient(broker, clientId);
}
