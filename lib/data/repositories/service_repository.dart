import '../../models/service.dart';
import '../db/app_database.dart';

class ServiceRepository {
  Future<List<Service>> getAll({bool activeOnly = false}) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'services',
      where: activeOnly ? 'is_active = 1' : null,
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(Service.fromMap).toList();
  }

  Future<Service> create(Service service) async {
    final db = await AppDatabase.instance.database;
    final id = await db.insert('services', service.toMap());
    return service.copyWith(id: id);
  }

  Future<void> update(Service service) async {
    final db = await AppDatabase.instance.database;
    await db.update('services', service.toMap(),
        where: 'id = ?', whereArgs: [service.id]);
  }

  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('services', where: 'id = ?', whereArgs: [id]);
  }
}
