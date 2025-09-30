import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;
  Database get db => _db!;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'hierarchy_demo.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
    await _seedIfEmpty();
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('admin','user'))
      );
    ''');

    await db.execute('''
      CREATE TABLE employees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT,
        branch_id TEXT,
        name TEXT NOT NULL,
        current_position TEXT NOT NULL CHECK(current_position IN ('EPC','EPD','GEPD')),
        manager_id INTEGER NOT NULL,
        FOREIGN KEY(manager_id) REFERENCES employees(id)
      );
    ''');

    await db.execute('CREATE INDEX idx_employees_position ON employees(current_position);');
    await db.execute('CREATE INDEX idx_employees_manager ON employees(manager_id);');
    await db.execute('CREATE INDEX idx_employees_code ON employees(code);');
  }

  // === NEW: reset employees to initial seed ===
  Future<void> resetEmployeesToSeed() async {
    await db.transaction((txn) async {
      await txn.delete('employees');
    });
    await _seedIfEmpty();
  }

  Future<void> _seedIfEmpty() async {
    // Seed default users if none exist yet
    final countUsers = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM users'),
    ) ?? 0;
    if (countUsers == 0) {
      await db.insert('users', {
        'username': 'admin',
        'password': 'admin123',
        'role': 'admin',
      });
      await db.insert('users', {
        'username': 'user',
        'password': 'user123',
        'role': 'user',
      });
    }
    final countEmps = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM employees'),
    )!;
    if (countEmps == 0) {
      // === DATA ATASAN ===
      final edoId = await db.insert('employees', {
        'code': 'JK03320', 'branch_id': 'JKT', 'name': 'EDO APRIANTO',
        'current_position': 'GEPD', 'manager_id': 0,
      });
      await db.update('employees', {'manager_id': edoId}, where: 'id = ?', whereArgs: [edoId]);

      final nurId = await db.insert('employees', {
        'code': 'BD03143', 'branch_id': 'BDG', 'name': 'NUR ISLAMI Y LUTHFIATI',
        'current_position': 'EPD', 'manager_id': edoId,
      });

      final fitriId = await db.insert('employees', {
        'code': 'PL02005', 'branch_id': 'PLB', 'name': 'FITRI HANDAYANI, AMG',
        'current_position': 'EPD', 'manager_id': edoId,
      });

      final mariaId = await db.insert('employees', {
        'code': 'SB01153', 'branch_id': 'SBY', 'name': 'MARIA LUALIA',
        'current_position': 'GEPD', 'manager_id': 0,
      });
      await db.update('employees', {'manager_id': mariaId}, where: 'id = ?', whereArgs: [mariaId]);

      // === DATA MEMBER (EPC) ===
      await db.insert('employees', {
        'code': 'BD03177','branch_id': 'BDG','name': 'SHINTA DAMAYANTI','current_position': 'EPC','manager_id': edoId,
      });
      await db.insert('employees', {
        'code': 'PK00068','branch_id': 'PKB','name': 'NIA SEMARTIANA','current_position': 'EPC','manager_id': edoId,
      });
      await db.insert('employees', {
        'code': 'BK00158','branch_id': 'BKS','name': 'FARAH AMALIA','current_position': 'EPC','manager_id': nurId,
      });
      await db.insert('employees', {
        'code': 'BD03203','branch_id': 'BDG','name': 'ROBI ACHIRUDIN.S','current_position': 'EPC','manager_id': nurId,
      });
      await db.insert('employees', {
        'code': 'JG09298','branch_id': 'JGY','name': 'SUSIAMI INDRIANI','current_position': 'EPC','manager_id': fitriId,
      });
      await db.insert('employees', {
        'code': 'MD00436','branch_id': 'MDN','name': 'SARAH PAMELA','current_position': 'EPC','manager_id': fitriId,
      });
      await db.insert('employees', {
        'code': 'SB01310','branch_id': 'SBY','name': 'HANATRI PUTRI MARATONI','current_position': 'EPC','manager_id': mariaId,
      });
      await db.insert('employees', {
        'code': 'TG00154','branch_id': 'TGR','name': 'YANA FEBRINA','current_position': 'EPC','manager_id': mariaId,
      });
    }
  }
}