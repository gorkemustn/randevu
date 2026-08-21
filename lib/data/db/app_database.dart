import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/day_template.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _open();
  }

  Future<Database> _open() async {
    final directory = await getApplicationDocumentsDirectory();
    final dbPath = join(directory.path, 'randevu.db');

    return openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE services (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            price REAL,
            is_active INTEGER NOT NULL DEFAULT 1,
            sort_order INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phone TEXT NOT NULL UNIQUE,
            name TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phone TEXT NOT NULL,
            customer_name TEXT,
            service_id INTEGER NOT NULL,
            service_name TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            date TEXT NOT NULL,
            start_minutes INTEGER NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL,
            started_at TEXT,
            notification_id INTEGER
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_appointments_date ON appointments(date)');

        await db.execute('''
          CREATE TABLE day_templates (
            weekday INTEGER PRIMARY KEY,
            is_open INTEGER NOT NULL,
            open_minutes INTEGER NOT NULL,
            close_minutes INTEGER NOT NULL,
            break_start_minutes INTEGER,
            break_end_minutes INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE day_exceptions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL UNIQUE,
            closed_all_day INTEGER NOT NULL DEFAULT 0,
            override_open_minutes INTEGER,
            override_close_minutes INTEGER,
            blocked_ranges_json TEXT NOT NULL DEFAULT '[]'
          )
        ''');

        final batch = db.batch();
        for (var weekday = 1; weekday <= 7; weekday++) {
          batch.insert(
              'day_templates', DayTemplate.defaultFor(weekday).toMap());
        }
        for (final service in _defaultServices) {
          batch.insert('services', service);
        }
        await batch.commit(noResult: true);
      },
    );
  }

  static final List<Map<String, dynamic>> _defaultServices = [
    {
      'name': 'Saç',
      'duration_minutes': 20,
      'price': null,
      'is_active': 1,
      'sort_order': 0,
    },
    {
      'name': 'Sakal',
      'duration_minutes': 15,
      'price': null,
      'is_active': 1,
      'sort_order': 1,
    },
    {
      'name': 'Saç + Sakal',
      'duration_minutes': 35,
      'price': null,
      'is_active': 1,
      'sort_order': 2,
    },
  ];
}
