
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';

class TaskListPage extends StatelessWidget {
  TaskListPage({super.key});

  final TaskController controller = Get.find<TaskController>();

  void showTaskOptions(BuildContext context, Task task) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),

        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),

        child: Wrap(
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                "Task Options",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Edit option
            ListTile(
              leading: const Icon(
                Icons.edit,
                color: Colors.blue,
              ),
              title: const Text("Edit Task"),

              onTap: () {
                Get.back();

                Get.toNamed(
                  '/add',
                  arguments: task,
                );
              },
            ),

            // Complete or Pending option
            ListTile(
              leading: Icon(
                task.isDone
                    ? Icons.radio_button_unchecked
                    : Icons.check_circle,
                color: Colors.green,
              ),

              title: Text(
                task.isDone
                    ? "Mark as Pending"
                    : "Mark as Complete",
              ),

              onTap: () {
                controller.toggleTask(task);
                Get.back();
              },
            ),

            // Delete option
            ListTile(
              leading: const Icon(
                Icons.delete,
                color: Colors.red,
              ),
              title: const Text(
                "Delete Task",
                style: TextStyle(color: Colors.red),
              ),

              onTap: () {
                Get.back();
                confirmDelete(context, task);
              },
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Delete confirmation alert
  void confirmDelete(BuildContext context, Task task) {
    Get.dialog(
      AlertDialog(
        title: const Text("Delete Task?"),

        content: Text(
          "Are you sure you want to delete '${task.title}'?",
        ),

        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text("Cancel"),
          ),

          TextButton(
            onPressed: () {
              controller.deleteTask(task);
              Get.back();

              Get.snackbar(
                "Deleted",
                "Task deleted successfully",
              );
            },

            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text("Task Manager"),
      ),

      body: Column(
        children: [

          GetBuilder<TaskController>(
            id: 'summary',

            builder: (c) {
              return Padding(
                padding: const EdgeInsets.all(15),

                child: Text(
                  "Total: ${c.total}   Done: ${c.doneCount}   Pending: ${c.pendingCount}",

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),

          // Filters
          Obx(() {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,

              children: [
                for (var f in ['All', 'Pending', 'Done'])
                  ChoiceChip(
                    label: Text(f),
                    selected: controller.filter.value == f,

                    onSelected: (_) {
                      controller.setFilter(f);
                    },
                  ),
              ],
            );
          }),

          const Divider(),


          Expanded(
            child: Obx(() {
              var list = controller.filteredTasks;

              if (list.isEmpty) {
                return const Center(
                  child: Text(
                    "No tasks",
                    style: TextStyle(fontSize: 20),
                  ),
                );
              }

              return ListView.builder(
                itemCount: list.length,

                itemBuilder: (context, index) {
                  var task = list[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),

                    child: ListTile(
                      leading: Checkbox(
                        value: task.isDone,

                        onChanged: (_) {
                          controller.toggleTask(task);
                        },
                      ),

                      title: Text(
                        task.title,

                        style: TextStyle(
                          fontSize: 20,

                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),

                      subtitle: Text(
                        task.isDone ? "Completed" : "Pending",
                      ),

                      // Three-dot menu
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert),

                        onPressed: () {
                          showTaskOptions(context, task);
                        },
                      ),
                    ),
                  );
                },
              );
            }),
          ),


          Padding(
            padding: const EdgeInsets.all(15),

            child: SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed: () {
                  Get.toNamed('/add');
                },

                child: const Text(
                  "Add Task",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
