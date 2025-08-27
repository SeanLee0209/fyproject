import 'package:flutter/material.dart';
import 'counselling_request_service.dart';

class AdminCounsellingPage extends StatefulWidget {
  const AdminCounsellingPage({super.key});

  @override
  State<AdminCounsellingPage> createState() => _AdminCounsellingPageState();
}

class _AdminCounsellingPageState extends State<AdminCounsellingPage> {
  List<Map<String, dynamic>> get counsellingRequests =>
      CounsellingRequestService().requests;

  void _updateStatus(int index, String status) {
    setState(() {
      counsellingRequests[index]["status"] = status;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Request marked as $status")),
    );
  }

  void _scheduleSession(BuildContext context, int index) {
    TextEditingController dateController = TextEditingController();
    TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Schedule Session"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: "Date & Time",
                hintText: "e.g. 2025-08-30 10:00 AM",
              ),
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: "Notes",
                hintText: "Add counselling details",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                counsellingRequests[index]["status"] =
                    "Scheduled: ${dateController.text}";
                counsellingRequests[index]["notes"] = noteController.text;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Counselling Panel"),
        centerTitle: true,
      ),
      body: counsellingRequests.isEmpty
          ? const Center(child: Text("No counselling requests yet."))
          : ListView.builder(
              itemCount: counsellingRequests.length,
              itemBuilder: (context, index) {
                var request = counsellingRequests[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(request["username"]),
                    subtitle: Text(
                        "Issue: ${request["issue"]}\nStatus: ${request["status"]}"),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == "Approve") {
                          _updateStatus(index, "Approved");
                        } else if (value == "Reject") {
                          _updateStatus(index, "Rejected");
                        } else if (value == "Schedule") {
                          _scheduleSession(context, index);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "Approve",
                          child: Text("Approve"),
                        ),
                        const PopupMenuItem(
                          value: "Reject",
                          child: Text("Reject"),
                        ),
                        const PopupMenuItem(
                          value: "Schedule",
                          child: Text("Schedule Session"),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
