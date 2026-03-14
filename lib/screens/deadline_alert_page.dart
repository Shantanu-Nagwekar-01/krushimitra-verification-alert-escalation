import 'package:flutter/material.dart';
import 'document_upload_screen.dart';
import '../services/notification_service.dart';

class DeadlineAlertPage extends StatefulWidget {
  const DeadlineAlertPage({super.key});

  @override
  State<DeadlineAlertPage> createState() => _DeadlineAlertPageState();
}

class _DeadlineAlertPageState extends State<DeadlineAlertPage> {
  final NotificationService notificationService = NotificationService();

  List<Map<String, dynamic>> savedSchemes = [
    {"name": "PM-KISAN", "deadline": DateTime(2026, 3, 15)},
    {"name": "PMFBY Crop Insurance", "deadline": DateTime(2026, 3, 13)},
    {"name": "Soil Health Card", "deadline": DateTime(2026, 4, 10)},
  ];

  List<String> alerts = [];

  @override
  void initState() {
    super.initState();
    checkDeadlines();
  }

  void checkDeadlines() {
    DateTime today = DateTime.now();

    List<String> tempAlerts = [];

    for (var scheme in savedSchemes) {
      DateTime deadline = scheme["deadline"];

      int daysLeft = deadline.difference(today).inDays;

      if (daysLeft <= 3 && daysLeft >= 0) {
        tempAlerts.add(
          "${scheme["name"]} deadline in $daysLeft day(s). Apply soon!",
        );

        // send SMS through n8n → Twilio
        notificationService.sendDeadlineSMS(scheme["name"]);
      }
    }

    setState(() {
      alerts = tempAlerts;
    });
  }

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saved Schemes")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            const Text(
              "Your Interested Schemes",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: savedSchemes.length,
                itemBuilder: (context, index) {
                  var scheme = savedSchemes[index];

                  return Card(
                    child: ListTile(
                      title: Text(scheme["name"]),
                      subtitle: Text(
                        "Deadline: ${formatDate(scheme["deadline"])}",
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Deadline Alerts",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            alerts.isEmpty
                ? const Text("No urgent deadlines")
                : Column(
                    children: alerts.asMap().entries.map((entry) {
                      int index = entry.key;
                      String alert = entry.value;

                      return Dismissible(
                        key: Key(alert),

                        direction: DismissDirection.endToStart,

                        onDismissed: (direction) {
                          setState(() {
                            alerts.removeAt(index);
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Alert removed")),
                          );
                        },

                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),

                        child: Card(
                          color: Colors.orange.shade100,
                          child: ListTile(
                            leading: const Icon(
                              Icons.warning,
                              color: Colors.orange,
                            ),
                            title: Text(alert),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DocumentUploadScreen(),
                  ),
                );
              },
              child: const Text("Upload Document"),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
