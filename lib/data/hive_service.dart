import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/project_model.dart';
import '../models/task_model.dart';

const projectsBoxName = 'projectsBox';
const tasksBoxName = 'tasksBox';

class HiveService {
  static const _secureStorage = FlutterSecureStorage();
  static const _encryptionKeyStorageKey = 'taskflow_hive_encryption_key';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(ProjectAdapter());
    Hive.registerAdapter(TaskAdapter());

    final cipher = await _getOrCreateCipher();

    await _openBoxSafely<Project>(projectsBoxName, cipher);
    await _openBoxSafely<Task>(tasksBoxName, cipher);
  }

  // Récupère la clé de chiffrement stockée, ou en génère une nouvelle au tout premier lancement.
  static Future<HiveAesCipher> _getOrCreateCipher() async {
    final existing = await _secureStorage.read(key: _encryptionKeyStorageKey);
    List<int> keyBytes;
    if (existing != null) {
      keyBytes = base64Decode(existing);
    } else {
      keyBytes = Hive.generateSecureKey();
      await _secureStorage.write(
        key: _encryptionKeyStorageKey,
        value: base64Encode(keyBytes),
      );
    }
    return HiveAesCipher(keyBytes);
  }

  /// Ouvre une box avec le chiffrement activé.
  static Future<Box<T>> _openBoxSafely<T>(
    String name,
    HiveAesCipher cipher,
  ) async {
    try {
      return await Hive.openBox<T>(name, encryptionCipher: cipher);
    } catch (e) {
      debugPrint(
        'HiveService: impossible d\'ouvrir "$name" avec le chiffrement '
        '(probablement d\'anciennes données non chiffrées). '
        'Réinitialisation de cette box. Détail : $e',
      );
      await Hive.deleteBoxFromDisk(name);
      return Hive.openBox<T>(name, encryptionCipher: cipher);
    }
  }

  static Box<Project> get projectsBox => Hive.box<Project>(projectsBoxName);
  static Box<Task> get tasksBox => Hive.box<Task>(tasksBoxName);
}
