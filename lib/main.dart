import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_management_mini_app/models/project_model.dart';
import 'package:task_management_mini_app/models/task_model.dart';
import 'package:task_management_mini_app/screen/home_page.dart';
import 'package:task_management_mini_app/screen/login_page.dart';


void main()async{
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(ProjectAdapter());
  Hive.registerAdapter(TaskAdapter());

  await Hive.openBox<Project>('projects');
  await Hive.openBox<Task>('tasks');


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        textTheme: GoogleFonts.poppinsTextTheme()
      ),
      // home: LoginPage(),
      home: LoginPage(),
    );
  }
}
