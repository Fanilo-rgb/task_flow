import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_flow/models/project_model.dart';
import 'package:task_flow/models/task_model.dart';

const projectsBoxName = 'projectsBox';
const tasksBoxName = 'tasksBox';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(ProjectAdapter());
    Hive.registerAdapter(TaskAdapter());

    await Hive.openBox<Project>(projectsBoxName);
    await Hive.openBox<Task>(tasksBoxName);

    // place pour le chiffrement
  }

  static Box<Project> get projectsBox => Hive.box<Project>(projectsBoxName);
  static Box<Task> get tasksBox => Hive.box<Task>(tasksBoxName);
}
