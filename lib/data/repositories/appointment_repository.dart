import 'package:sqflite/sqflite.dart';

import '../../models/appointment.dart';
import '../../utils/date_utils.dart';
import '../db/app_database.dart';

class AppointmentRepository {
  Future<List<Appointment>> getForDate(String date) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'appointments',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'start_minutes ASC',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  Future<List<Appointment>> getBetween(String startDate, String endDate) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'appointments',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC, start_minutes ASC',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  /// Bugünden itibaren, henüz başlamamış/iptal edilmemiş randevuları
  /// kronolojik sırada döner — Ana Ekran'daki kaydırılabilir müşteri
  /// kuyruğu budur.
  Future<List<Appointment>> getUpcomingScheduled(DateTime now,
      {int limit = 50}) async {
    final db = await AppDatabase.instance.database;
    final today = formatDateKey(now);
    final rows = await db.query(
      'appointments',
      where: 'date >= ? AND status = ?',
      whereArgs: [today, AppointmentStatus.scheduled.name],
      orderBy: 'date ASC, start_minutes ASC',
      limit: limit,
    );
    return rows.map(Appointment.fromMap).toList();
  }

  Future<Appointment> create(Appointment appointment) async {
    final db = await AppDatabase.instance.database;
    final id = await db.insert('appointments', appointment.toMap());
    return appointment.copyWith(id: id);
  }

  Future<void> update(Appointment appointment) async {
    final db = await AppDatabase.instance.database;
    await db.update('appointments', appointment.toMap(),
        where: 'id = ?', whereArgs: [appointment.id]);
  }

  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countBetween(String startDate, String endDate,
      {bool excludeCancelled = true}) async {
    final db = await AppDatabase.instance.database;
    final where = excludeCancelled
        ? 'date >= ? AND date <= ? AND status != ?'
        : 'date >= ? AND date <= ?';
    final args = excludeCancelled
        ? [startDate, endDate, AppointmentStatus.cancelled.name]
        : [startDate, endDate];
    final result = await db.rawQuery(
        'SELECT COUNT(*) as c FROM appointments WHERE $where', args);
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
