import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/finance_binding.dart';
import 'bindings/splash_binding.dart';
import 'screens/add_edit_transaction_page.dart';
import 'screens/home_page.dart';
import 'screens/splash_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finance Tracker',
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => SplashPage(), binding: SplashBinding()),
        GetPage(name: '/home', page: () => HomePage(), binding: FinanceBinding()),
        GetPage(name: '/add', page: () => AddEditTransactionPage()),
      ],
    );
  }
}