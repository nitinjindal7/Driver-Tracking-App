import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/location_point.dart';

class DbService {
  static Database? _db;

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'driver_saarthi.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''CREATE TABLE locations(id INTEGER PRIMARY KEY AUTOINCREMENT, latitude REAL, longitude REAL, timestamp INTEGER)''');
      await db.execute('''CREATE TABLE routes(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, data TEXT)''');
      await db.execute('''CREATE TABLE shifts(id INTEGER PRIMARY KEY AUTOINCREMENT, start INTEGER, end INTEGER, note TEXT)''');
    });
  }

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<void> insertLocation(LocationPoint p) async {
    final database = await db;
    await database.insert('locations', p.toMap());
  }

  static Future<List<LocationPoint>> getLocations() async {
    final database = await db;
    final rows = await database.query('locations', orderBy: 'timestamp DESC');
    return rows.map((r) => LocationPoint.fromMap(r)).toList();
  }

  static Future<void> clearLocations() async {
    final database = await db;
    await database.delete('locations');
  }
}
