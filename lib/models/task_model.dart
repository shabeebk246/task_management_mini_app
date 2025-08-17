import 'package:hive/hive.dart';
part 'task_model.g.dart';

@HiveType(typeId: 1)
class Subtask extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool done;

  Subtask({required this.title, this.done = false});
}

@HiveType(typeId: 2)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  String status;

  @HiveField(3)
  String priority;

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime dueDate;

  @HiveField(6)
  int estimate;

  @HiveField(7)
  int timeSpent;

  @HiveField(8)
  List<String> labels;

  @HiveField(9)
  List<String> assignees;

  @HiveField(10)
  List<Subtask> subtasks;

  @HiveField(10)
  bool isCompleted;

  Task({
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.status = "In Progress",
    this.priority = "Medium",
    DateTime? startDate,
    DateTime? dueDate,
    this.estimate = 0,
    this.timeSpent = 0,
    List<String>? labels,
    List<String>? assignees,
    List<Subtask>? subtasks,
  })  : startDate = startDate ?? DateTime.now(),
        dueDate = dueDate ?? DateTime.now().add(Duration(days: 7)),
        labels = labels ?? [],
        assignees = assignees ?? [],
        subtasks = subtasks ?? [];

}
