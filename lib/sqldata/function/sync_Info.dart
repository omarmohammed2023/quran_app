import 'package:system_quran/sqldata/data/sqlift.dart';

class SyncInfo {
  SqlDB sqlDB = SqlDB();

  Future<String> getLastSyncTime(String tableName) async {
    final result = await sqlDB.readData(
      "SELECT last_sync FROM sync_info WHERE table_name = '$tableName'",
    );
    if (result.isNotEmpty) {
      return result.first['last_sync'] as String;
    } else {
      // في حال لم تتم المزامنة من قبل، نرجع تاريخ قديم جدًا
      return "2000-01-01 00:00:00";
    }
  }
}
