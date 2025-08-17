import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskDetailPage extends StatefulWidget {
  final Task task;
  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late Task task;

  final List<String> statusOptions = ["In Progress", "Blocked", "In Review", "Done"];
  final List<String> priorityOptions = ["Low", "Medium", "Hard", "Critical"];

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "In Progress":
        return Colors.blue;
      case "Blocked":
        return Colors.red;
      case "In Review":
        return Colors.orange;
      case "Done":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color getPriorityColor(String priority) {
    switch (priority) {
      case "Low":
        return Colors.grey;
      case "Medium":
        return Colors.blue;
      case "Hard":
        return Colors.orange;
      case "Critical":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> pickDate(bool isStartDate) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? task.startDate : task.dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          task.startDate = picked;
        } else {
          task.dueDate = picked;
        }
        task.save();
      });
    }
  }

  void editEstimateOrTimeSpent(bool isEstimate) {
    TextEditingController controller = TextEditingController(
        text: isEstimate ? task.estimate.toString() : task.timeSpent.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEstimate ? "Edit Estimate (h)" : "Edit Time Spent (h)"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              int val = int.tryParse(controller.text.trim()) ?? 0;
              setState(() {
                if (isEstimate) task.estimate = val;
                else task.timeSpent = val;
                task.save();
              });
              Navigator.pop(context);
            },
            child: Text("Save"),
          )
        ],
      ),
    );
  }

  void addAssignee() {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Assignee"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Enter assignee name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              String name = controller.text.trim();
              if (name.isNotEmpty) {
                setState(() {
                  task.assignees.add(name);
                  task.save();
                });
                Navigator.pop(context);
              }
            },
            child: Text("Add"),
          )
        ],
      ),
    );
  }

  void addSubtask() {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Subtask"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Subtask title",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  task.subtasks.add(Subtask(title: controller.text.trim()));
                  task.save();
                });
                Navigator.pop(context);
              }
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Title + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(task.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                DropdownButton<String>(
                  value: task.status,
                  underline: SizedBox(),
                  items: statusOptions.map((s) => DropdownMenuItem(
                    value: s,
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 12, color: getStatusColor(s)),
                        SizedBox(width: 6),
                        Text(s),
                      ],
                    ),
                  )).toList(),
                  onChanged: (val) {
                    setState(() {
                      task.status = val!;
                      task.save();
                    });
                  },
                ),
              ],
            ),

            Align(
              alignment: Alignment.centerRight,
              child: DropdownButton<String>(
                value: task.priority,
                underline: SizedBox(),
                items: priorityOptions.map((p) => DropdownMenuItem(
                  value: p,
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 12, color: getPriorityColor(p)),
                      SizedBox(width: 6),
                      Text(p),
                    ],
                  ),
                )).toList(),
                onChanged: (val) {
                  setState(() {
                    task.priority = val!;
                    task.save();
                  });
                },
              ),
            ),

            SizedBox(height: 12),
            Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(task.description),
            Divider(height: 32),

            // Timeline
            Text("Timeline", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => pickDate(true),
                  child: Text("Start: ${task.startDate.toLocal().toString().split(' ')[0]}",
                      style: TextStyle(decoration: TextDecoration.underline)),
                ),
                InkWell(
                  onTap: () => pickDate(false),
                  child: Text("Due: ${task.dueDate.toLocal().toString().split(' ')[0]}",
                      style: TextStyle(decoration: TextDecoration.underline)),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => editEstimateOrTimeSpent(true),
                  child: Text("Estimate: ${task.estimate}h",
                      style: TextStyle(decoration: TextDecoration.underline)),
                ),
                InkWell(
                  onTap: () => editEstimateOrTimeSpent(false),
                  child: Text("Time Spent: ${task.timeSpent}h",
                      style: TextStyle(decoration: TextDecoration.underline)),
                ),
              ],
            ),
            Divider(height: 32),

            // Labels
            Text("Labels", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Wrap(
              spacing: 5,
              children: task.labels.map((label) => Chip(label: Text(label))).toList(),
            ),
            Divider(height: 32),

            // Assignees
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Assignees", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: addAssignee,
                ),
              ],
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: task.assignees.map((user) => CircleAvatar(
                child: Text(user[0]),
                backgroundColor: Colors.blue.shade100,
              )).toList(),
            ),
            Divider(height: 32),

            // Subtasks
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Subtasks", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(icon: Icon(Icons.add), onPressed: addSubtask),
              ],
            ),
            SizedBox(height: 8),
            task.subtasks.isEmpty
                ? Text("No subtasks yet.")
                : Column(
              children: task.subtasks.map((sub) => CheckboxListTile(
                value: sub.done,
                title: Text(sub.title),
                onChanged: (val) {
                  setState(() {
                    sub.done = val!;
                    task.save();
                  });
                },
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
