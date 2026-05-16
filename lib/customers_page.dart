import 'package:flutter/material.dart';
import 'customer_detail_page.dart';

class CustomersPage extends StatefulWidget {

  final List<Map<String, dynamic>> customers;
  final List<Map<String, dynamic>> transactions; // ✅ ADDED

  const CustomersPage({
    super.key,
    required this.customers,
    required this.transactions, // ✅ ADDED
  });

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {

    final query = searchController.text.toLowerCase();

    final filtered = widget.customers.where((c) {
      return (c["name"]?.toLowerCase().contains(query) ?? false) ||
             (c["phone"]?.contains(query) ?? false);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Customers"),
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
                hintText: "Search customer...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
          ),

          // 📋 CUSTOMER LIST
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text("No customers found"))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {

                      final c = filtered[index];

                      int credit = c["credit"] ?? 0;
                      int paid = c["paid"] ?? 0;
                      int remaining = credit - paid;

                      return Container(
                        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 4,
                            )
                          ],
                        ),
                        child: ListTile(

                          // 🔹 AVATAR
                          leading: CircleAvatar(
                            child: Text(
                              (c["name"] != null && c["name"].isNotEmpty)
                                  ? c["name"][0].toUpperCase()
                                  : "?",
                            ),
                          ),

                          title: Text(c["name"] ?? "No Name"),
                          subtitle: Text(c["phone"] ?? ""),

                          // 🔹 REMAINING
                          trailing: Text(
                            "₹$remaining",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          // 🔥 UPDATED NAVIGATION
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CustomerDetailPage(customer: c),
                              ),
                            );

                            if (result != null) {
                              setState(() {
                                int index = widget.customers.indexOf(c);
                                widget.customers[index] = result;

                                // 🔥 ADD TRANSACTION
                                if (result["transaction"] != null) {
                                  widget.transactions.add(result["transaction"]);
                                }
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }
}