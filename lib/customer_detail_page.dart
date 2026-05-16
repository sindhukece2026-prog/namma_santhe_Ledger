import 'package:flutter/material.dart';

class CustomerDetailPage extends StatefulWidget {
  final Map<String, dynamic> customer;

  const CustomerDetailPage({super.key, required this.customer});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {

  late int credit;
  late int paid;

  @override
  void initState() {
    super.initState();
    credit = widget.customer["credit"] ?? 0;
    paid = widget.customer["paid"] ?? 0;
  }

  @override
  Widget build(BuildContext context) {

    int remaining = credit - paid;

    return Scaffold(
      appBar: AppBar(
  title: Text(widget.customer["name"] ?? "Customer"),
  backgroundColor: Colors.green,
  leading: IconButton(
    icon: Icon(Icons.arrow_back),
    onPressed: () {
      Navigator.pop(context, {
        ...widget.customer,
        "credit": credit,
        "paid": paid,
      });
    },
  ),
),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔹 INFO BOX (nice UI)
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text("Phone: ${widget.customer["phone"]}",
                      style: TextStyle(fontSize: 16)),

                  SizedBox(height: 15),

                  Text("Total Credit: ₹$credit",
                      style: TextStyle(color: Colors.red, fontSize: 16)),

                  Text("Total Paid: ₹$paid",
                      style: TextStyle(color: Colors.green, fontSize: 16)),

                  SizedBox(height: 10),

                  Text("Remaining: ₹$remaining",
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ),
            ),

            SizedBox(height: 30),

            // 🔥 BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [

                // ➕ ADD CREDIT
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => addAmount(isCredit: true),
                  icon: Icon(Icons.add),
                  label: Text("Add Credit"),
                ),

                // 💰 ADD PAYMENT
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => addAmount(isCredit: false),
                  icon: Icon(Icons.currency_rupee),
                  label: Text("Add Payment"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // 🔥 MAIN LOGIC FUNCTION
  void addAmount({required bool isCredit}) {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isCredit ? "Add Credit" : "Add Payment"),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: "Enter amount"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                int amount = int.tryParse(controller.text) ?? 0;

               setState(() {
  if (isCredit) {
    credit += amount;
  } else {
    paid += amount;
  }
});

// 🔥 ADD TRANSACTION ENTRY
Map<String, dynamic> transaction = {
  "name": widget.customer["name"],
  "amount": amount,
  "type": isCredit ? "credit" : "payment",
  "time": DateTime.now().toString(),
};

// 🔥 SEND BACK WITH TRANSACTION ALSO
Navigator.pop(context, {
  ...widget.customer,
  "credit": credit,
  "paid": paid,
  "transaction": transaction,
});

                // 🔥 ADDED: SEND UPDATED DATA BACK
               Navigator.pop(context, {
  ...widget.customer,
  "credit": credit,
  "paid": paid,
});
              },
              child: Text("Save"),
            )
          ],
        );
      },
    );
  }
}