import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:task_management_mini_app/models/project_model.dart';

class ArchivePage extends StatefulWidget {
  final List<Project> projects;
  const ArchivePage({super.key, required this.projects});

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {

  late Box<Project> projectBox;

  @override
  void initState() {
    super.initState();
    projectBox = Hive.box<Project>('projects');
  }

  @override
  Widget build(BuildContext context) {

    final archivedProjects = projectBox.values.where((p) => p.archived).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Archived Projects"),
      ),
      body: archivedProjects.isEmpty ? Center(child: Text("No Archived Projects"),)
          : ListView.separated(
        padding: EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final p = archivedProjects[index];
            return Card(
              color: Colors.grey.shade200,
              child: ListTile(
                title: Text(p.name),
                subtitle: Text(p.description),
                trailing: IconButton(
                  tooltip: "unarchive",
                  onPressed: () {
                    setState(() {
                      p.archived = false;
                      p.save();
                    });
                  },
                    icon: Icon(Icons.unarchive,color: Colors.blue,)
                ),
              ),
            );
          },
          separatorBuilder: (context, index) {
            return SizedBox(height: 8,);
          },
          itemCount: archivedProjects.length
      )
    );
  }
}
