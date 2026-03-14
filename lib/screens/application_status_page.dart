import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
final myPhone = dotenv.env['MY_PHONE'] ?? '';
final escalateUrl = dotenv.env['ESCALATE_ENDPOINT'] ?? '';

class ApplicationStatusPage extends StatefulWidget {
  const ApplicationStatusPage({super.key});

  @override
  State<ApplicationStatusPage> createState() => _ApplicationStatusPageState();
}

class _ApplicationStatusPageState extends State<ApplicationStatusPage> {
  bool isEscalating = false;

  /// Mock applications (for prototype demo)
  List<Map<String, dynamic>> applications = [
    {
      "scheme": "PM-KISAN",
      "status": "Rejected",
      "issue": "Aadhaar document mismatch during verification",
      "support": myPhone,
    },
    {
      "scheme": "PMFBY Crop Insurance",
      "status": "Pending",
      "issue": "Bank account not verified",
      "support": myPhone,
    },
    {
      "scheme": "Soil Health Card",
      "status": "Approved",
      "issue": "",
      "support": myPhone,
    },
  ];

  /// Escalate issue → triggers n8n webhook → AI call
  Future<void> escalateIssue(Map<String, dynamic> application) async {
    setState(() {
      isEscalating = true;
    });

    try {
      final url = Uri.parse(
        (baseUrl + escalateUrl),
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "scheme": application["scheme"],
          "issue": application["issue"],
          "support_number": application["support"],
        }),
      );

      setState(() {
        isEscalating = false;
      });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "AI Escalation Agent contacting help center for ${application["scheme"]}",
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Escalation failed")));
      }
    } catch (e) {
      setState(() {
        isEscalating = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Approved":
        return Colors.green;

      case "Pending":
        return Colors.orange;

      case "Rejected":
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Application Status")),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ListView.builder(
              itemCount: applications.length,
              itemBuilder: (context, index) {
                final app = applications[index];
                final status = app["status"];

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Scheme name
                        Text(
                          app["scheme"],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        /// Status
                        Row(
                          children: [
                            const Text(
                              "Status: ",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              status,
                              style: TextStyle(
                                color: getStatusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        /// Issue description
                        if (app["issue"].toString().isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Issue:",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(app["issue"]),
                            ],
                          ),

                        const SizedBox(height: 15),

                        /// Escalate button
                        if (status == "Rejected" || status == "Pending")
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.support_agent),
                              label: const Text("Escalate to Help Center"),
                              onPressed: () {
                                escalateIssue(app);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          /// Loading overlay
          if (isEscalating)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text(
                      "AI agent contacting help center...",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
