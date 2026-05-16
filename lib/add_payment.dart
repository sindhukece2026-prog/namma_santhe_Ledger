import 'package:flutter/material.dart';

class AddPaymentScreen extends StatelessWidget {
  final List<Map<String, dynamic>> customers;

  AddPaymentScreen({super.key, required this.customers});

  final TextEditingController amountController = TextEditingController();
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Payment"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            // 🔹 SELECT CUSTOMER
            DropdownButtonFormField<int>(
              value: selectedIndex,
              items: List.generate(customers.length, (index) {
                return DropdownMenuItem(
                  value: index,
                  child: Text(customers[index]["name"]),
                );
              }),
              onChanged: (value) {
                selectedIndex = value!;
              },
              decoration: InputDecoration(
                labelText: "Select Customer",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 15),

            // 🔹 AMOUNT
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Enter Amount",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              onPressed: () {
                int amount = int.parse(amountController.text);

                Navigator.pop(context, {
                  "index": selectedIndex,
                  "amount": amount,
                });
              },
              child: Text("Add Payment"),
            )
          ],
        ),
      ),
    );
  }
}