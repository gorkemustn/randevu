import '../../models/customer.dart';
import '../db/app_database.dart';

class CustomerRepository {
  /// Numaraya göre tam eşleşen müşteriyi döner (varsa). Yeni randevu
  /// ekranında telefon alanı yazılırken anlık eşleştirme için kullanılır.
  Future<Customer?> findByPhone(String phone) async {
    final db = await AppDatabase.instance.database;
    final rows =
        await db.query('customers', where: 'phone = ?', whereArgs: [phone]);
    if (rows.isEmpty) return null;
    return Customer.fromMap(rows.first);
  }

  Future<Customer> upsert(Customer customer) async {
    final db = await AppDatabase.instance.database;
    final existing = await findByPhone(customer.phone);
    if (existing == null) {
      final id = await db.insert('customers', customer.toMap());
      return customer.copyWith(id: id);
    }
    final merged = existing.copyWith(name: customer.name ?? existing.name);
    await db.update('customers', merged.toMap(),
        where: 'id = ?', whereArgs: [merged.id]);
    return merged;
  }

  Future<List<Customer>> getAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('customers', orderBy: 'name ASC');
    return rows.map(Customer.fromMap).toList();
  }
}
