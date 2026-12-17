
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final TaskController controller = Get.find<TaskController>();

  final TextEditingController titleController =
  TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  Task? task;

  bool get isEditing => task != null;

  @override
  void initState() {
    super.initState();

    task = Get.arguments as Task?;

    if (task != null) {
      titleController.text = task!.title;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(isEditing ? "Edit Task" : "Add Task"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: formKey,

          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Task title",
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter a title";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      if (isEditing) {
                        controller.updateTask(
                          task!,
                          titleController.text.trim(),
                        );

                        Get.back();

                        Get.snackbar(
                          "Success",
                          "Task updated successfully",
                        );
                      } else {
                        controller.addTask(
                          titleController.text.trim(),
                        );

                        Get.back();

                        Get.snackbar(
                          "Success",
                          "Task added successfully",
                        );
                      }
                    }
                  },

                  child: Text(
                    isEditing ? "Update Task" : "Save Task",
                    style: const TextStyle(fontSize: 18),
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
