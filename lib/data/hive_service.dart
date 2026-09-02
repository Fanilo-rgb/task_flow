import 'package:hive_flutter/hive_flutter.dart';
import '../models/project_model.dart';
import '../models/task_model.dart';

const projectsBoxName = 'projectsBox';
const tasksBoxName = 'tasksBox';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(ProjectAdapter());
    Hive.registerAdapter(TaskAdapter());

    await Hive.openBox<Project>(projectsBoxName);
    await Hive.openBox<Task>(tasksBoxName);

  }

  static Box<Project> get projectsBox => Hive.box<Project>(projectsBoxName);
  static Box<Task> get tasksBox => Hive.box<Task>(tasksBoxName);
}
