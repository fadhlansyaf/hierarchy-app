import 'package:sqflite/sqflite.dart';
import 'app_database.dart';
import '../models/employee.dart';

class EmployeeDao {
  final Database _db = AppDatabase.instance.db;

  Future<List<Employee>> all() async {
    final rows = await _db.query('employees', orderBy: 'current_position DESC, name ASC');
    return rows.map((e) => Employee.fromMap(e)).toList();
  }

  Future<List<Employee>> epcs() async {
    final rows = await _db.query(
      'employees',
      where: "current_position = 'EPC'",
      orderBy: 'name ASC',
    );
    return rows.map((e) => Employee.fromMap(e)).toList();
  }

  Future<List<Employee>> managers() async {
    final rows = await _db.query(
      'employees',
      where: "current_position IN ('EPD','GEPD')",
      orderBy: 'current_position DESC, name ASC',
    );
    return rows.map((e) => Employee.fromMap(e)).toList();
  }

  Future<List<Employee>> managersForDropdown({String? forPosition}) async {
    String where = "current_position IN ('EPD','GEPD')";
    if (forPosition == 'EPD') {
      where = "current_position = 'GEPD'";
    }
    final rows = await _db.query('employees', where: where, orderBy: 'name ASC');
    return rows.map((e) => Employee.fromMap(e)).toList();
  }

  Future<int> insert(Employee e) async {
    if (e.currentPosition == 'GEPD') {
      final newId = await _db.insert('employees', {
        'code': e.code,
        'branch_id': e.branchId,
        'name': e.name,
        'current_position': e.currentPosition,
        'manager_id': 0,
      });
      await _db.update('employees', {'manager_id': newId}, where: 'id = ?', whereArgs: [newId]);
      return newId;
    } else {
      final map = e.toMap()..remove('id');
      return await _db.insert('employees', map);
    }
  }

  Future<int> update(Employee e) async {
    if (e.id == null) throw ArgumentError('Cannot update without id');
    if (e.currentPosition == 'GEPD') {
      await _db.update('employees', {
        'code': e.code,
        'branch_id': e.branchId,
        'name': e.name,
        'current_position': e.currentPosition,
        'manager_id': e.id,
      }, where: 'id = ?', whereArgs: [e.id]);
      return e.id!;
    }
    return await _db.update('employees', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
  }

  Future<int> delete(int id) async {
    final cnt = Sqflite.firstIntValue(await _db.rawQuery(
      'SELECT COUNT(*) FROM employees WHERE manager_id = ? AND id != ?',
      [id, id],
    ))!;
    if (cnt > 0) throw StateError('Cannot delete: employee has subordinates.');
    return await _db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  /// JOIN-based report rows to match your screenshot
  Future<List<Map<String, Object?>>> reportRows() async {
    const sql = '''
      SELECT
        CASE
          WHEN gepd_direct.id IS NOT NULL THEN gepd_direct.code
          WHEN epd.manager_id = epd.id THEN epd.code
          ELSE gepd_via_epd.code
        END AS m_mst_gepd,
        CASE
          WHEN gepd_direct.id IS NOT NULL THEN gepd_direct.name
          WHEN epd.manager_id = epd.id THEN epd.name
          ELSE gepd_via_epd.name
        END AS NameGEPD,
        CASE
          WHEN gepd_direct.id IS NOT NULL THEN gepd_direct.code
          ELSE epd.code
        END AS m_mst_epd,
        CASE
          WHEN gepd_direct.id IS NOT NULL THEN gepd_direct.name
          ELSE epd.name
        END AS NameEPD,
        epc.branch_id AS m_branch_id,
        epc.name      AS m_name
      FROM employees epc
      LEFT JOIN employees epd
        ON epd.id = epc.manager_id
       AND epd.current_position IN ('EPD','GEPD')
      LEFT JOIN employees gepd_direct
        ON gepd_direct.id = epc.manager_id
       AND gepd_direct.current_position = 'GEPD'
      LEFT JOIN employees gepd_via_epd
        ON gepd_via_epd.id = epd.manager_id
       AND gepd_via_epd.current_position = 'GEPD'
      WHERE epc.current_position = 'EPC'
      ORDER BY m_mst_gepd, m_mst_epd, epc.branch_id, epc.name;
    ''';
    return await _db.rawQuery(sql);
  }
}