import 'package:sqflite/sqflite.dart';
import 'app_database.dart';
import '../models/app_user.dart';

class UserDao {
  final Database _db = AppDatabase.instance.db;

  Future<AppUser?> authenticate(String username, String password) async {
    final rows = await _db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return AppUser(
      id: r['id'] as int,
      username: r['username'] as String,
      role: r['role'] as String,
    );
  }
}