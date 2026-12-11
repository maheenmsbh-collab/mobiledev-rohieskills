
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskPage(),
    );
  }
}

class TaskPage extends StatefulWidget {
  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<String> tasks = ["Buy groceries", "Finish assignment", "Make ppt"];
  List<String> favorites = [];

  TextEditingController taskController = TextEditingController();
  OverlayEntry? overlayEntry;


  void showAddDialog() {
    taskController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Add Task"),
          content: TextField(
            controller: taskController,
            decoration: InputDecoration(hintText: "Enter task"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (taskController.text.isNotEmpty) {
                  setState(() {
                    tasks.add(taskController.text);
                  });
                }
                Navigator.pop(dialogContext);
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }


  void showEditDialog(int index) {
    taskController.text = tasks[index];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Edit Task"),
          content: TextField(
            controller: taskController,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (taskController.text.isNotEmpty) {
                  setState(() {
                    // If this task was a favorite, update its name there too
                    int favIndex = favorites.indexOf(tasks[index]);
                    if (favIndex != -1) {
                      favorites[favIndex] = taskController.text;
                    }
                    tasks[index] = taskController.text;
                  });
                  refreshOverlay();
                }
                Navigator.pop(dialogContext);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }


  void showDeleteDialog(int index) async {
    var response = await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Delete Task"),
          content: Text("Are you sure you want to delete this task?"),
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
      setState(() {
        favorites.remove(tasks[index]);
        tasks.removeAt(index);
      });
      refreshOverlay();
    }
  }


  void showOptions(int index) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                tasks[index],
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.edit),
              title: Text("Edit"),
              onTap: () {
                Navigator.pop(sheetContext);
                showEditDialog(index);
              },
            ),
            ListTile(
              leading: Icon(Icons.favorite),
              title: Text("Add to Favorite"),
              onTap: () {
                Navigator.pop(sheetContext);
                addToFavorite(index);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete),
              title: Text("Delete"),
              onTap: () {
                Navigator.pop(sheetContext);
                showDeleteDialog(index);
              },
            ),
          ],
        );
      },
    );
  }


  void addToFavorite(int index) {
    if (!favorites.contains(tasks[index])) {
      setState(() {
        favorites.add(tasks[index]);
      });
    }
    showOverlay();
  }

  void showOverlay() {
    if (overlayEntry != null) {
      overlayEntry!.markNeedsBuild();
      return;
    }

    overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: 100,
          right: 20,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 250,
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Favorites",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  if (favorites.isEmpty) Text("No favorites yet"),
                  for (var item in favorites)
                    Text("- " + item, style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: closeOverlay,
                    child: Text("Close"),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(overlayEntry!);
  }

  void closeOverlay() {
    overlayEntry?.remove();
    overlayEntry = null;
  }

  void refreshOverlay() {
    overlayEntry?.markNeedsBuild();
  }

  @override
  void dispose() {
    closeOverlay();
    taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text("My Tasks"),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: showOverlay,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: showAddDialog,
        child: Icon(Icons.add),
      ),
      body: tasks.isEmpty
          ? Center(
        child: Text("No tasks yet", style: TextStyle(fontSize: 22)),
      )
          : ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          return ListTile(

            leading: Icon(
              Icons.check_circle_outline,
              color: Colors.grey,
            ),
            title: Text(
              tasks[index],
              style: TextStyle(fontSize: 22),
            ),
            trailing: IconButton(
              icon: Icon(Icons.more_vert),
              onPressed: () {
                showOptions(index);
              },
            ),
          );
        },
      ),
    );
  }
}





