import '../../models/day_exception.dart';
import '../../models/day_template.dart';
import '../db/app_database.dart';

class WorkingHoursRepository {
  Future<Map<int, DayTemplate>> getWeeklyTemplate() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('day_templates', orderBy: 'weekday ASC');
    return {
      for (final row in rows)
        (row['weekday'] as int): DayTemplate.fromMap(row),
    };
  }

  Future<void> updateDayTemplate(DayTemplate template) async {
    final db = await AppDatabase.instance.database;
    await db.update('day_templates', template.toMap(),
        where: 'weekday = ?', whereArgs: [template.weekday]);
  }

  Future<DayException?> getException(String date) async {
    final db = await AppDatabase.instance.database;
    final rows =
        await db.query('day_exceptions', where: 'date = ?', whereArgs: [date]);
    if (rows.isEmpty) return null;
    return DayException.fromMap(rows.first);
  }

  Future<void> saveException(DayException exception) async {
    final db = await AppDatabase.instance.database;
    final existing = await getException(exception.date);
    if (existing == null) {
      await db.insert('day_exceptions', exception.toMap());
    } else {
      await db.update('day_exceptions', exception.toMap(),
          where: 'date = ?', whereArgs: [exception.date]);
    }
  }

  Future<void> clearException(String date) async {
    final db = await AppDatabase.instance.database;
    await db.delete('day_exceptions', where: 'date = ?', whereArgs: [date]);
  }
}
