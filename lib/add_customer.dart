import 'package:flutter/material.dart';

class AddCustomerScreen extends StatefulWidget {
  final List<Map<String, dynamic>> customers;

  const AddCustomerScreen({super.key, required this.customers});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Customer"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Customer Name",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              decoration: InputDecoration(
                labelText: "Phone Number",
                border: OutlineInputBorder(),
                counterText: "",
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              onPressed: () {
                String name = nameController.text.trim();
                String phone = phoneController.text.trim();

                if (name.isEmpty || phone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Enter all details")),
                  );
                  return;
                }

                if (phone.length != 10) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Phone must be 10 digits")),
                  );
                  return;
                }

                bool exists = widget.customers.any((c) =>
                    c["name"].toLowerCase() == name.toLowerCase() ||
                    c["phone"] == phone);

                if (exists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Customer already exists")),
                  );
                  return;
                }

                Navigator.pop(context, {
                  "name": name,
                  "phone": phone,
                });
              },
              child: Text("Save Customer"),
            )
          ],
        ),
      ),
    );
  }
}