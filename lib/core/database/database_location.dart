import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../config.dart';

const databaseName = AppConfig.databaseName;

/// The live database file. Backup and restore swap this file, so the app
/// opens it from the same place.
Future<File> databaseFile() async {
  final dir = await getApplicationDocumentsDirectory();
  return File(p.join(dir.path, '$databaseName.sqlite'));
}
