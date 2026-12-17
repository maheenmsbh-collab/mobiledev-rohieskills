import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../models/transaction_model.dart';

// Used for both adding and editing a transaction
class AddEditTransactionPage extends StatefulWidget {
  @override
  State<AddEditTransactionPage> createState() => _AddEditTransactionPageState();
}

class _AddEditTransactionPageState extends State<AddEditTransactionPage> {
  final FinanceController controller = Get.find<FinanceController>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  TransactionModel? existing; // null = adding, not null = editing
  String type = 'Expense';
  String category = '';
  DateTime date = DateTime.now();

  // categories depend on the selected type
  List<String> get categories {
    if (type == 'Income') {
      return controller.incomeCategories;
    } else {
      return controller.expenseCategories;
    }
  }

  @override
  void initState() {
    super.initState();

    // when editing, the transaction is sent as an argument
    existing = Get.arguments as TransactionModel?;

    if (existing != null) {
      titleController.text = existing!.title;
      amountController.text = existing!.amount.toString();
      type = existing!.type;
      category = existing!.category;
      date = existing!.date;
    } else {
      category = categories.first;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  void save() {
    if (formKey.currentState!.validate()) {
      double amount = double.parse(amountController.text);

      if (existing == null) {
        // add a new transaction
        controller.addTransaction(
          TransactionModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: titleController.text.trim(),
            amount: amount,
            category: category,
            date: date,
            type: type,
          ),
        );
      } else {
        // update the existing one (same id)
        controller.updateTransaction(
          TransactionModel(
            id: existing!.id,
            title: titleController.text.trim(),
            amount: amount,
            category: category,
            date: date,
            type: type,
          ),
        );
      }

      Get.back(); // go back to the home screen
    }
  }

  // simple box: grey outline normally, teal outline when selected
  Widget optionBox(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.teal : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        title: Text(existing == null ? "Add Transaction" : "Edit Transaction"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type: Income / Expense
              Text("Type", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Row(
                children: [
                  for (var t in ['Income', 'Expense'])
                    Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: optionBox(t, type == t, () {
                        setState(() {
                          type = t;
                          category = categories.first; // categories changed
                        });
                      }),
                    ),
                ],
              ),
              SizedBox(height: 20),

              // Title
              TextFormField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter a title";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 20),

              // Amount
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "Amount (Rs)",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter an amount";
                  }
                  double? amount = double.tryParse(value);
                  if (amount == null) {
                    return "Please enter a valid number";
                  } else if (amount <= 0) {
                    return "Amount must be greater than 0";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 20),

              // Category
              Text("Category", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var c in categories)
                    optionBox(c, category == c, () {
                      setState(() {
                        category = c;
                      });
                    }),
                ],
              ),
              SizedBox(height: 20),

              // Date
              Text("Date", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.calendar_today),
                title: Text("${date.day}/${date.month}/${date.year}"),
                trailing: TextButton(
                  onPressed: pickDate,
                  child: Text("Change"),
                ),
              ),
              SizedBox(height: 20),

              // Save
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: save,
                  child: Text(
                    existing == null ? "Save Transaction" : "Update Transaction",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}