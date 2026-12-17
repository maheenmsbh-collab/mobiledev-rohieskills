
import 'package:get/get.dart';

import '../models/task.dart';

class TaskController extends GetxController {
  var tasks = <Task>[].obs;
  var filter = 'All'.obs;

  List<Task> get filteredTasks {
    if (filter.value == 'Done') {
      return tasks.where((t) => t.isDone).toList();
    } else if (filter.value == 'Pending') {
      return tasks.where((t) => !t.isDone).toList();
    } else {
      return tasks.toList();
    }
  }

  int get total => tasks.length;
  int get doneCount => tasks.where((t) => t.isDone).length;
  int get pendingCount => total - doneCount;


  void addTask(String title) {
    tasks.add(Task(title));
    update(['summary']);
  }

  
  void updateTask(Task task, String title) {
    task.title = title;
    tasks.refresh();
    update(['summary']);
  }


  void toggleTask(Task task) {
    task.isDone = !task.isDone;
    tasks.refresh();
    update(['summary']);
  }

  void deleteTask(Task task) {
    tasks.remove(task);
    update(['summary']);
  }

  void setFilter(String value) {
    filter.value = value;
  }
}
