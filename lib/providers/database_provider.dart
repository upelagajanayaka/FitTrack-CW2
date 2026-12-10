import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/local/database_service.dart';

final databaseProvider = FutureProvider((ref) async {
  return DatabaseService.instance.database;
});
