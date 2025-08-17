import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_management_mini_app/screen/archive_page.dart';
import 'package:task_management_mini_app/screen/task_detail_page.dart';
import 'package:task_management_mini_app/screen/task_page.dart';

import '../models/project_model.dart';

class HomePage extends StatefulWidget {
  final bool isAdmin;
  const HomePage({super.key, required this.isAdmin});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  late Box<Project> projectBox;

  @override
  void initState() {
    super.initState();
    projectBox = Hive.box<Project>('projects');
  }
  List<Project> projects = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Task Manager"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.archive),
            tooltip: "Archived Projects",
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ArchivePage(projects: projectBox.values.toList()),
                ),
              );
              setState(() {

              });
              }
          ),
        ],
      ),
      body:ValueListenableBuilder(
          valueListenable: projectBox.listenable(),
          builder: (context, Box<Project> box, child) {
            final activeProjects = box.values.where((p) => !p.archived,).toList();
            if(activeProjects.isEmpty){
              return  Center(child: Text("No active projects"));
            }
            return  ListView(
              padding: EdgeInsets.all(16),
              children: [
                Text(
                  "Active Projects",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                ...activeProjects
                    .map(
                      (p) => InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskPage(project: p, isAdmin: widget.isAdmin,),
                        ),
                      );
                    },
                    child: Card(
                      color: Colors.grey.shade200,
                      child: ListTile(
                        title: Text(p.name),
                        subtitle: Text(p.description),
                        trailing: IconButton(
                          onPressed: () {
                            setState(() {
                              p.archived = true;
                              p.save();
                            });
                          },
                          icon: Icon(Icons.archive_outlined),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
      ),
      floatingActionButton:widget.isAdmin? FloatingActionButton.extended(
        onPressed: createProject,
        label: Text("Create Project"),
        icon: Icon(Icons.add),
      ):null,
    );
  }

  void createProject() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    bool isArchived = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text("New Project"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(labelText: "Project Name"),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: descController,
                    decoration: InputDecoration(labelText: "Description"),
                    maxLines: 3,
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Archived"),
                      Switch(
                        value: isArchived,
                        onChanged: (val) {
                          setDialogState(() {
                            isArchived = val;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty &&
                      descController.text.isNotEmpty) {
                    final newProject =
                        Project(
                          name: nameController.text,
                          description: descController.text,
                          archived: isArchived,
                        );
                    projectBox.add(newProject);
                    Navigator.pop(context);
                  }
                },
                child: Text("Create"),
              ),
            ],
          );
        },
      ),
    );
  }
}
