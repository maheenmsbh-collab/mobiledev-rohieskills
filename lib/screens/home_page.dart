import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'dashboard_page.dart';
import 'transactions_page.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final HomeController home = Get.find<HomeController>();
    final List<Widget> pages = [DashboardPage(), TransactionsPage()];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        title: Text("Finance Tracker"),
      ),
      body: Column(
        children: [
          // the selected tab
          Expanded(
            child: Obx(() {
              return pages[home.tabIndex.value];
            }),
          ),

          // Add button
          Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Get.toNamed('/add');
                },
                child: Text("Add Transaction", style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          currentIndex: home.tabIndex.value,
          selectedItemColor: Colors.teal,
          onTap: home.changeTab,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
            BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "Transactions"),
          ],
        );
      }),
    );
  }
}