import 'package:flutter/material.dart';

class UserHistoryPage extends StatelessWidget {
  const UserHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data for now (you can replace with real database or API data later)
    final List<Map<String, String>> historyData = [
      {
        "userID": "U001",
        "username": "Alice",
        "chatTime": "2025-08-27 10:15",
        "history": "Asked about chatbot usage"
      },
      {
        "userID": "U002",
        "username": "Bob",
        "chatTime": "2025-08-27 10:20",
        "history": "Uploaded an image for recognition"
      },
      {
        "userID": "U003",
        "username": "Charlie",
        "chatTime": "2025-08-27 10:30",
        "history": "Requested CBT techniques"
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("User History"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal, // allows scrolling if table is wide
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(Colors.blue.shade100),
            border: TableBorder.all(color: Colors.grey.shade300, width: 1),
            columns: const [
              DataColumn(label: Text("User ID")),
              DataColumn(label: Text("Username")),
              DataColumn(label: Text("Chat Time")),
              DataColumn(label: Text("History")),
            ],
            rows: historyData
                .map(
                  (row) => DataRow(
                    cells: [
                      DataCell(Text(row["userID"]!)),
                      DataCell(Text(row["username"]!)),
                      DataCell(Text(row["chatTime"]!)),
                      DataCell(Text(row["history"]!)),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
