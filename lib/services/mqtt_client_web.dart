import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_browser_client.dart';

MqttClient createMQTTClient(String broker, String clientId) {
  return MqttBrowserClient(broker, clientId);
}
