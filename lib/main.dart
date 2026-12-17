import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/splash_binding.dart';
import 'bindings/task_binding.dart';
import 'screens/add_task_page.dart';
import 'screens/splash_page.dart';
import 'screens/task_list_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => SplashPage(), binding: SplashBinding()),
        GetPage(name: '/home', page: () => TaskListPage(), binding: TaskBinding()),
        GetPage(name: '/add', page: () => AddTaskPage()),
      ],
    );
  }
}