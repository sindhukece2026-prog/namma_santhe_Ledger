import 'package:flutter/material.dart';
import 'add_customer.dart';
import 'add_credit.dart';
import 'add_payment.dart';
import 'transactions_page.dart';
import 'customers_page.dart';
import 'customer_detail_page.dart';
List<Map<String, dynamic>> transactions = [];


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  List<Map<String, dynamic>> transactions = [];
  List<Map<String, dynamic>> customers = [];

  int selectedIndex = 0; // ✅ navigation fix

  int getTotalCredit() {
    int total = 0;
    for (var c in customers) {
      total += (c["credit"] ?? 0) as int;
    }
    return total;
  }

  int getTotalPaid() {
    int total = 0;
    for (var c in customers) {
      total += (c["paid"] ?? 0) as int;
    }
    return total;
  }

  int getPending() {
    return getTotalCredit() - getTotalPaid();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff5f5f5),

      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Namma-Santhe Ledger",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Simplified Digital Khata",
                style: TextStyle(fontSize: 12)),
          ],
        ),
      ),

      body: getSelectedPage(), // ✅ navigation switch

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Customers"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "Transactions"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Reports"),
        ],
      ),
    );
  }

  // ✅ SWITCH SCREEN
  Widget getSelectedPage() {
  if (selectedIndex == 0) {
    return SingleChildScrollView(child: homeUI());
  } else if (selectedIndex == 1) {
    return CustomersPage(
  customers: customers,
  transactions: transactions,
); // 👈 ADD THIS
  } else if (selectedIndex == 2) {
    return TransactionsPage(transactions: transactions);
  } else {
    return Center(child: Text("Reports Page"));
  }
}

  // ✅ HOME UI
  Widget homeUI() {
    return Column(
      children: [

        SizedBox(height: 10),

        // 🔹 ACTION BUTTONS
        Container(
          margin: EdgeInsets.symmetric(horizontal: 12),
          padding: EdgeInsets.all(12),
          decoration: cardStyle(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [

              // ADD CUSTOMER
              GestureDetector(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => AddCustomerScreen(customers: customers),),
                  );

                  if (result != null) {
                    setState(() {
                      customers.add({
                        "name": result["name"],
                        "phone": result["phone"],
                        "credit": 0,
                        "paid": 0,
                      });
                    });
                  }
                },
                child: actionButton(Icons.person_add, "Add\nCustomer"),
              ),

              // ADD CREDIT
              GestureDetector(
                onTap: () async {
                  if (customers.isEmpty) return;

                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddCreditScreen(customers: customers),
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      customers[result["index"]]["credit"] += result["amount"];

                      transactions.add({
                        "name": customers[result["index"]]["name"],
                        "amount": result["amount"],
                        "type": "credit",
                        "time": DateTime.now().toString(),
                      });
                    });
                  }
                },
                child: actionButton(Icons.add_shopping_cart, "Add\nCredit"),
              ),

              // PAYMENT (FIXED)
              GestureDetector(
                onTap: () async {
                  if (customers.isEmpty) return;

                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddPaymentScreen(customers: customers),
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      customers[result["index"]]["paid"] += result["amount"];

                      transactions.add({
                        "name": customers[result["index"]]["name"],
                        "amount": result["amount"],
                        "type": "payment",
                        "time": DateTime.now().toString(),
                      });
                    });
                  }
                },
                child: actionButton(Icons.currency_rupee, "Payment"),
              ),

              // SUMMARY
              GestureDetector(
              onTap: () {

  int totalCredit = 0;
  int totalPaid = 0;
  int pendingCustomers = 0;
  int todayCollection = 0;

  DateTime now = DateTime.now();

  // 🔹 CUSTOMER DATA
  for (var c in customers) {
    int credit = c["credit"] ?? 0;
    int paid = c["paid"] ?? 0;

    totalCredit += credit;
    totalPaid += paid;

    if (credit - paid > 0) {
      pendingCustomers++;
    }
  }

  // 🔹 TRANSACTION DATA (today collection)
  for (var t in transactions) {
    if (t["type"] == "payment") {
DateTime time = DateTime.parse(t["time"].toString());

if (time.day == now.day &&
    time.month == now.month &&
    time.year == now.year) {

  todayCollection += int.tryParse(t["amount"].toString()) ?? 0;
}
      if (time.day == now.day &&
          time.month == now.month &&
          time.year == now.year) {
        todayCollection += int.tryParse(t["amount"].toString()) ?? 0;
      }
    }
  }

  int pending = totalCredit - totalPaid;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      title: Text("Summary"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text("Total Credit: ₹$totalCredit",
              style: TextStyle(color: Colors.red)),

          Text("Total Paid: ₹$totalPaid",
              style: TextStyle(color: Colors.green)),

          Text("Pending: ₹$pending",
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              )),

          SizedBox(height: 10),

          Text("Customers Pending: $pendingCustomers",
              style: TextStyle(fontWeight: FontWeight.w500)),

          Text("Today's Collection: ₹$todayCollection",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              )),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("OK"),
        )
      ],
    ),
  );
},
                child: actionButton(Icons.bar_chart, "Summary"),
              ),
            ],
          ),
        ),

        SizedBox(height: 15),

        // 🔹 SUMMARY CARD
        Container(
          margin: EdgeInsets.symmetric(horizontal: 12),
          padding: EdgeInsets.all(16),
          decoration: cardStyle(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              summaryItem("Customers", customers.length.toString()),
              summaryItem("Credit", "₹${getTotalCredit()}"),
              summaryItem("Paid", "₹${getTotalPaid()}"),
              summaryItem("Pending", "₹${getPending()}", isRed: true),
            ],
          ),
        ),

        SizedBox(height: 15),

        // 🔹 CUSTOMER LIST
        Container(
          margin: EdgeInsets.symmetric(horizontal: 12),
          padding: EdgeInsets.all(12),
          decoration: cardStyle(),
          child: Column(
            children: [
              Text("Customers",
                  style: TextStyle(fontWeight: FontWeight.bold)),

             
                 // 🔹 CUSTOMER LIST (UPDATED UI)
Container(
  margin: EdgeInsets.symmetric(horizontal: 12),
  padding: EdgeInsets.all(12),
  decoration: cardStyle(),
  child: Column(
    children: [

      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Customers",
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),

      SizedBox(height: 10),

      customers.isEmpty
          ? Text("No customers added")
          : Column(
              children: customers.map((customer) {

                int remaining =
                    (customer["credit"] ?? 0) -
                    (customer["paid"] ?? 0);

                return Container(
                  margin: EdgeInsets.symmetric(vertical: 6),
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Text(
                        customer["name"][0].toUpperCase(),
                        style: TextStyle(color: Colors.green),
                      ),
                    ),
                    title: Text(customer["name"]),
                    subtitle: Text(customer["phone"]),
                    trailing: Text(
                      "₹$remaining",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
    ],
  ),
),
            ],
          ),
        ),

        SizedBox(height: 20),
      ],
    );
  }

  // 🔹 UI helpers
  BoxDecoration cardStyle() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(color: Colors.grey.shade300, blurRadius: 5),
      ],
    );
  }

  Widget actionButton(IconData icon, String text) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(icon, color: Colors.green),
        ),
        SizedBox(height: 5),
        Text(text, textAlign: TextAlign.center),
      ],
    );
  }

  Widget summaryItem(String title, String value, {bool isRed = false}) {
    return Column(
      children: [
        Text(title),
        Text(value,
            style: TextStyle(
                color: isRed ? Colors.red : Colors.black,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}