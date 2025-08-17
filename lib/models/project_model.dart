import 'package:hive/hive.dart';
part 'project_model.g.dart';

@HiveType(typeId: 0)
class Project extends HiveObject{
  @HiveField(0)
   final String name;

  @HiveField(1)
   final String description;

  @HiveField(2)
   bool archived;
   // List<SubTask> tasks;

   Project({
    required this.name,
     required this.description,
     this.archived = false,
     // this.tasks =const [],
});
}