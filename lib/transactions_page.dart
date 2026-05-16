import 'package:flutter/material.dart';

class TransactionsPage extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;

  const TransactionsPage({super.key, required this.transactions});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {

    // 🔍 SEARCH QUERY
    final query = searchController.text.toLowerCase();

    // 🔍 FILTER (name + amount + type)
    final filtered = widget.transactions.where((t) {
      return (t["name"]?.toLowerCase().contains(query) ?? false) ||
             (t["amount"].toString().contains(query)) ||
             (t["type"]?.toLowerCase().contains(query) ?? false);
    }).toList().reversed.toList();

    // 📅 GROUPING
    List<Map<String, dynamic>> today = [];
    List<Map<String, dynamic>> yesterday = [];
    List<Map<String, dynamic>> older = [];

    DateTime now = DateTime.now();

    for (var t in filtered) {
      DateTime time = DateTime.parse(t["time"]);

      if (time.day == now.day &&
          time.month == now.month &&
          time.year == now.year) {
        today.add(t);
      } else if (time.day == now.day - 1 &&
          time.month == now.month &&
          time.year == now.year) {
        yesterday.add(t);
      } else {
        older.add(t);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Transaction History"),
        backgroundColor: Colors.green,
      ),

      body: Column(
        children: [

          // 🔍 SEARCH BAR
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search customer / amount / type",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text("No transactions found"))
                : ListView(
                    children: [

                      buildSection("Today", today),
                      buildSection("Yesterday", yesterday),
                      buildSection("Older", older),

                    ],
                  ),
          )
        ],
      ),
    );
  }

  // 📦 SECTION BUILDER
  Widget buildSection(String title, List<Map<String, dynamic>> data) {
    if (data.isEmpty) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Padding(
          padding: EdgeInsets.all(10),
          child: Text(
            title,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),

        ...data.map((t) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.grey.shade300, blurRadius: 4)
              ],
            ),
            child: ListTile(
              leading: Icon(
                t["type"] == "credit"
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: t["type"] == "credit"
                    ? Colors.red
                    : Colors.green,
              ),

              title: Text(
                t["type"] == "credit"
                    ? "${t["name"]} (Credit)"
                    : "${t["name"]} (Payment)",
              ),

              subtitle: Text(t["time"]),

              trailing: Text(
                "₹${t["amount"]}",
                style: TextStyle(
                  color: t["type"] == "credit"
                      ? Colors.red
                      : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList()
      ],
    );
  }
}