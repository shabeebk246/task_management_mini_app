import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_management_mini_app/screen/task_detail_page.dart';

import '../models/project_model.dart';
import '../models/task_model.dart';

class TaskPage extends StatefulWidget {
  final Project project;
  final bool isAdmin;
  const TaskPage({super.key, required this.project, required this.isAdmin});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  late Box<Task> taskBox;

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box<Task>('tasks');
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      body: ValueListenableBuilder(
        valueListenable: taskBox.listenable(),
        builder: (context, Box<Task> box, child) {
          final tasks = box.values.toList();

          final totalTask = tasks.length;
          final completedTask = tasks.where((t) => t.isCompleted).length;
          final pendingTask = totalTask - completedTask;
          final progress = totalTask == 0 ? 0.0 : completedTask / totalTask;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(12),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Project Status",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            buildStatusTile("Total", totalTask, Colors.blue),
                            buildStatusTile(
                              "Completed",
                              completedTask,
                              Colors.green,
                            ),
                            buildStatusTile("Pending", pendingTask, Colors.red),
                          ],
                        ),
                        SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade300,
                          color: Colors.green,
                        ),
                        SizedBox(height: 8),
                        Text(
                          "${(progress * 100).toStringAsFixed(1)} % Completed",
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TaskDetailPage( task: task,),
                          ),
                        ),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(12),
                          ),
                          child: ListTile(
                            leading: IconButton(
                              icon: Icon(
                                task.isCompleted
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: task.isCompleted
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  task.isCompleted = !task.isCompleted;
                                  task.save();
                                });
                              },
                            ),
                            title: Text(task.title),
                            subtitle: Text(task.description),
                            trailing: PopupMenuButton(
                              onSelected:(value) {
                                if(value == "edit"){
                                  showEditTask(task);
                                }
                                else if(value == 'delete'){
                                  deleteTask(task);
                                }
                              },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: "edit",
                                      child:Text("Edit")
                                  ),
                                  PopupMenuItem(
                                    value: "delete",
                                      child: Text("Delete"))
                                ],)
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return SizedBox(height: 5);
                    },
                    itemCount: tasks.length,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: widget.isAdmin ?FloatingActionButton.extended(
        onPressed: showAddTask,
        label: Text("Create Task"),
        icon: Icon(Icons.add),
      ):null,
    );
  }

  Future<void> addTask(String title, String description) async {
    final newTask = Task(
      title: title,
      description: description,
    );
    await taskBox.add(newTask);
  }
  Widget buildStatusTile(String title, int count, Color color) {
    return Column(
      children: [

        Text(
          "$count",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: color,
          ),
        ),
        SizedBox(height: 4),
        Text(title, style: TextStyle(color: Colors.black54)),
      ],
    );
  }

  void showEditTask(Task task) {
    final titleController = TextEditingController(text: task.title);
    final descController = TextEditingController(text: task.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty &&
                      descController.text.isNotEmpty) {
                    updateTask(
                        task, titleController.text, descController.text);
                    Navigator.pop(context);
                  }
                },
                child: const Text("Save"))
          ],
        );
      }
        );
      }

  Future<void> updateTask(Task task, String newTitle, String newDescription) async {
    task.title = newTitle;
    task.description = newDescription;
    await task.save();
    setState(() {

    });
  }

  Future<void> deleteTask(Task task) async {
    await task.delete();
  }

  void showAddTask() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descController,
                decoration: InputDecoration(labelText: "Description"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    descController.text.isNotEmpty) {
                  addTask(titleController.text, descController.text);
                  Navigator.pop(context);
                }
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }
}
