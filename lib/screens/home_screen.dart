import 'package:flutter/material.dart';
import 'package:abcdmqtt/widgets/custom_button.dart';
import 'package:abcdmqtt/widgets/custom_textfeild.dart';
import 'package:abcdmqtt/widgets/message_card.dart';
import 'package:abcdmqtt/widgets/status_card.dart';
import '../services/mqtt_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MQTTService mqttService = MQTTService();
  bool isConnected = false;

  final brokerController = TextEditingController(text: "127.0.0.1");

  final portController = TextEditingController(text: "1883");

  final clientController = TextEditingController(text: "Flutter_Client");

  final publishTopicController = TextEditingController(
    text: "iot_display/display_to_application",
  );

  final subscribeTopicController = TextEditingController(
    text: "iot_display/application_to_display",
  );

  final messageController = TextEditingController();

  List<String> messages = ["Waiting for broker..."];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "MQTT Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusCard(isConnected: isConnected),

            const SizedBox(height: 25),

            const Text(
              "Broker Details",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),

            const SizedBox(height: 15),

            CustomTextField(
              controller: brokerController,
              hint: "Broker IP",
              icon: Icons.language,
            ),

            const SizedBox(height: 15),

            CustomTextField(
              controller: portController,
              hint: "Port",
              icon: Icons.settings_ethernet,
            ),

            const SizedBox(height: 15),

            CustomTextField(
              controller: clientController,
              hint: "Client ID",
              icon: Icons.person,
            ),

            const SizedBox(height: 25),

            const Text(
              "MQTT Topics",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),

            const SizedBox(height: 15),

            CustomTextField(
              controller: publishTopicController,
              hint: "Publish Topic",
              icon: Icons.upload,
              readOnly: true,
            ),

            const SizedBox(height: 15),

            CustomTextField(
              controller: subscribeTopicController,
              hint: "Subscribe Topic",
              icon: Icons.download,
              readOnly: true,
            ),

            const SizedBox(height: 25),

            CustomTextField(
              controller: messageController,
              hint: "Enter Message",
              icon: Icons.message,
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    title: "CONNECT",
                    icon: Icons.wifi,
                    color: Colors.green,
                    onTap: () async {
                      bool connected = await mqttService.connect(
                        broker: brokerController.text,
                        port: int.parse(portController.text),
                        clientId: clientController.text,
                      );

                      if (connected) {
                        setState(() {
                          isConnected = true;
                        });

                        mqttService.listen((message) {
                          print("Received : $message");

                          setState(() {
                            if (messages.length == 1 &&
                                messages.first == "Waiting for broker...") {
                              messages.clear();
                            }

                            messages.insert(0, message);
                          });

                          // Agar receive hua message wapas publish karna hai
                          mqttService.publish(message);
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: CustomButton(
                    title: "PUBLISH",
                    icon: Icons.send,
                    color: Colors.indigo,
                    onTap: () {
                      mqttService.publish(messageController.text);

                      messageController.clear();
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Received Messages",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return MessageCard(message: messages[index]);
              },
            ),
          ],
        ),
      ),
    );
  }
}
