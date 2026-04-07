import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hostel_care.db');
    // Increment version to force recreation/seeding
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Drop and recreate tables to ensure seed data is applied
        await db.execute('DROP TABLE IF EXISTS complaints');
        await db.execute('DROP TABLE IF EXISTS users');
        await _onCreate(db, newVersion);
      },
    );
  }

  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _onCreate(Database db, int version) async {
    // User Table
    await db.execute('''
      CREATE TABLE users(
        _id TEXT PRIMARY KEY,
        name TEXT,
        email TEXT UNIQUE,
        passwordHash TEXT,
        role TEXT,
        hostelId TEXT,
        createdAt TEXT
      )
    ''');

    // Complaint Table
    await db.execute('''
      CREATE TABLE complaints(
        _id TEXT PRIMARY KEY,
        userId TEXT,
        title TEXT,
        description TEXT,
        category TEXT,
        location TEXT,
        priority TEXT,
        status TEXT,
        assignedTo TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY(userId) REFERENCES users(_id)
      )
    ''');

    // Seed Data
    final String defaultPasswordHash = _hashPassword(
      'password123',
    ); // Default password
    final String now = DateTime.now().toIso8601String();

    await db.insert('users', {
      '_id': '1',
      'name': 'Rajan Imeet',
      'email': 'rajanimeet08@gmail.com',
      'passwordHash': defaultPasswordHash,
      'role': 'Student',
      'hostelId': 'H1',
      'createdAt': now,
    });

    await db.insert('users', {
      '_id': '2',
      'name': 'Raju Bhai',
      'email': 'rajubhai@gmail.com',
      'passwordHash': defaultPasswordHash,
      'role': 'Warden',
      'hostelId': 'H1',
      'createdAt': now,
    });

    await db.insert('users', {
      '_id': '3',
      'name': 'Shreedeep',
      'email': 'shreedeep@gmail.com',
      'passwordHash': defaultPasswordHash,
      'role': 'Admin',
      'hostelId': 'H1',
      'createdAt': now,
    });
  }
}
