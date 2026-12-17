import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../models/transaction_model.dart';

class TransactionsPage extends StatelessWidget {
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

  void showOptions(BuildContext context, TransactionModel transaction) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                transaction.title,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              subtitle: Text("${transaction.category} - ${transaction.type}"),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.edit),
              title: Text("Edit"),
              onTap: () {
                Navigator.pop(sheetContext);
                Get.toNamed('/add', arguments: transaction);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete),
              title: Text("Delete"),
              onTap: () {
                Navigator.pop(sheetContext);
                showDeleteDialog(context, transaction);
              },
            ),
          ],
        );
      },
    );
  }

  void showDeleteDialog(BuildContext context, TransactionModel transaction) async {
    final FinanceController controller = Get.find<FinanceController>();

    var response = await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Delete Transaction"),
          content: Text("Are you sure you want to delete \"${transaction.title}\"?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text("Delete"),
            ),
          ],
        );
      },
    );

    if (response == true) {
      controller.deleteTransaction(transaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final FinanceController controller = Get.find<FinanceController>();

    return Column(
      children: [
        Obx(() {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var f in ['All', 'Income', 'Expense'])
                optionBox(f, controller.filter.value == f, () {
                  controller.setFilter(f);
                }),
            ],
          );
        }),
        Divider(),


        Expanded(
          child: Obx(() {
            var groups = controller.groupedTransactions;

            if (groups.isEmpty) {
              return Center(
                child: Text("No transactions yet", style: TextStyle(fontSize: 20)),
              );
            }

            List<String> categories = groups.keys.toList();

            return ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                String category = categories[index];
                var items = groups[category]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.teal[50],
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Row(
                        children: [
                          Text(
                            category,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Spacer(),
                          Text("${items.length} item(s)"),
                        ],
                      ),
                    ),

                    for (var t in items)
                      ListTile(
                        title: Text(t.title, style: TextStyle(fontSize: 18)),
                        subtitle: Text("${t.dateText}  |  ${t.type}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${t.type == 'Income' ? '+' : '-'} Rs ${t.amount.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: t.type == 'Income' ? Colors.green : Colors.red,
                              ),
                            ),

                            IconButton(
                              icon: Icon(Icons.more_vert),
                              onPressed: () {
                                showOptions(context, t);
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            );
          }),
        ),
      ],
    );
  }
}