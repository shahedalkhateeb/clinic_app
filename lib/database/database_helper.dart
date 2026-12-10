import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/appointment_model.dart';
import '../models/department_model.dart';
import '../models/doctor_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static const String _databaseName = 'clinic.db';
  static const int _databaseVersion = 2;

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createMainTables(db);
        await _insertSeedData(db);
        await _createExtraTables(db);
        await _insertSeedReviews(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createExtraTables(db);
          await _insertSeedReviews(db);
        }
      },
    );
  }


  Future<void> _createMainTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        image TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE doctors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        department_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        specialty TEXT,
        experience INTEGER,
        rating REAL,
        price REAL,
        image TEXT,
        FOREIGN KEY (department_id) REFERENCES departments (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        appointment_date TEXT NOT NULL,
        appointment_time TEXT NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (doctor_id) REFERENCES doctors (id)
      )
    ''');
  }


  Future<void> _insertSeedData(Database db) async {
    final departments = [
      {'id': 1, 'name': 'Cardiology', 'image': 'assets/images/departments/cardiology.png'},
      {'id': 2, 'name': 'Dentistry', 'image': 'assets/images/departments/dentistry.png'},
      {'id': 3, 'name': 'Ophthalmology', 'image': 'assets/images/departments/ophthalmology.png'},
      {'id': 4, 'name': 'Dermatology', 'image': 'assets/images/departments/dermatology.png'},
      {'id': 5, 'name': 'Orthopedics', 'image': 'assets/images/departments/orthopedics.png'},
      {'id': 6, 'name': 'Pediatrics', 'image': 'assets/images/departments/pediatrics.png'},
      {'id': 7, 'name': 'Urology', 'image': 'assets/images/departments/urology.png'},
      {'id': 8, 'name': 'Gynecology and Obstetrics', 'image': 'assets/images/departments/gynecology.png'},
    ];
    for (final department in departments) {
      await db.insert('departments', department);
    }

    final doctors = [
      {'id': 1, 'department_id': 1, 'name': 'Dr. Ahmad Al-Masri', 'specialty': 'Cardiologist', 'experience': 15, 'rating': 4.8, 'price': 300},
      {'id': 2, 'department_id': 1, 'name': 'Dr. Sara Al-Haddad', 'specialty': 'Cardiac Catheterization', 'experience': 10, 'rating': 4.7, 'price': 280},
      {'id': 3, 'department_id': 2, 'name': 'Dr. Khaled Al-Najjar', 'specialty': 'Orthodontics', 'experience': 12, 'rating': 4.6, 'price': 150},
      {'id': 4, 'department_id': 2, 'name': 'Dr. Laila Hamdan', 'specialty': 'Root Canal Treatment', 'experience': 8, 'rating': 4.5, 'price': 130},
      {'id': 5, 'department_id': 3, 'name': 'Dr. Mahmoud Salem', 'specialty': 'Eye Surgery', 'experience': 14, 'rating': 4.8, 'price': 250},
      {'id': 6, 'department_id': 3, 'name': 'Dr. Huda Issa', 'specialty': 'Retina Specialist', 'experience': 9, 'rating': 4.6, 'price': 220},
      {'id': 7, 'department_id': 4, 'name': 'Dr. Nadine Farhat', 'specialty': 'Dermatologist', 'experience': 11, 'rating': 4.7, 'price': 180},
      {'id': 8, 'department_id': 4, 'name': 'Dr. Omar Al-Shami', 'specialty': 'Cosmetic & Laser', 'experience': 7, 'rating': 4.4, 'price': 200},
      {'id': 9, 'department_id': 5, 'name': 'Dr. Yousef Al-Bakri', 'specialty': 'Orthopedic Surgery', 'experience': 18, 'rating': 4.9, 'price': 320},
      {'id': 10, 'department_id': 5, 'name': 'Dr. Rana Al-Khatib', 'specialty': 'Physical Therapy', 'experience': 6, 'rating': 4.3, 'price': 160},
      {'id': 11, 'department_id': 6, 'name': 'Dr. Mona Al-Ali', 'specialty': 'Pediatrician', 'experience': 13, 'rating': 4.8, 'price': 170},
      {'id': 12, 'department_id': 6, 'name': 'Dr. Tareq Al-Dabbagh', 'specialty': 'Neonatology', 'experience': 9, 'rating': 4.6, 'price': 190},
      {'id': 13, 'department_id': 7, 'name': 'Dr. Ibrahim Qasem', 'specialty': 'Urologist', 'experience': 16, 'rating': 4.7, 'price': 260},
      {'id': 14, 'department_id': 7, 'name': 'Dr. Yasmin Al-Zoubi', 'specialty': 'Kidney & Urinary Tract', 'experience': 8, 'rating': 4.5, 'price': 230},
      {'id': 15, 'department_id': 8, 'name': 'Dr. Dina Al-Rifai', 'specialty': 'Obstetrics & Gynecology', 'experience': 14, 'rating': 4.9, 'price': 270},
      {'id': 16, 'department_id': 8, 'name': 'Dr. Reem Al-Omari', 'specialty': 'High-Risk Pregnancy', 'experience': 10, 'rating': 4.6, 'price': 250},
    ];
    for (final doctor in doctors) {
      await db.insert('doctors', {
        ...doctor,
        'image': 'assets/images/doctors/doctor_${doctor['id']}.png',
      });
    }
  }


  Future<void> _createExtraTables(Database db) async {
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        UNIQUE (user_id, doctor_id),
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (doctor_id) REFERENCES doctors (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        doctor_id INTEGER NOT NULL,
        user_id INTEGER,
        reviewer_name TEXT NOT NULL,
        rating REAL NOT NULL,
        comment TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (doctor_id) REFERENCES doctors (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        sender TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (doctor_id) REFERENCES doctors (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
  }

  Future<void> _insertSeedReviews(Database db) async {
    const names = ['Omar K.', 'Lina H.', 'Sami R.', 'Noor A.', 'Hadi M.'];
    const comments = [
      'A wonderful and understanding doctor, he explained everything.',
      'Punctual, never late, and the performance was excellent.',
      'The best doctor I have ever dealt with, the follow-up was excellent.',
      'The service was very good, but the wait at the clinic was long.',
      'Very professional and kind with patients.',
    ];
    const ratings = [5.0, 5.0, 4.0, 4.0, 5.0];
    final now = DateTime.now();

    for (int doctorId = 1; doctorId <= 16; doctorId++) {
      for (int j = 0; j < 3; j++) {
        final i = (doctorId + j) % 5;
        await db.insert('reviews', {
          'doctor_id': doctorId,
          'user_id': null,
          'reviewer_name': names[i],
          'rating': ratings[i],
          'comment': comments[i],
          'created_at':
              now.subtract(Duration(days: 3 + doctorId + j * 5)).toIso8601String(),
        });
      }
    }
  }


  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUserByEmailAndPassword(
      String email, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final result =
        await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<bool> isEmailTaken(String email, {int? exceptUserId}) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: exceptUserId == null ? 'email = ?' : 'email = ? AND id != ?',
      whereArgs: exceptUserId == null ? [email] : [email, exceptUserId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> resetPassword(
      String email, String phone, String newPassword) async {
    final db = await database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'email = ? AND phone = ?',
      whereArgs: [email, phone],
    );
  }


  Future<List<DepartmentModel>> getDepartments() async {
    final db = await database;
    final result = await db.query('departments', orderBy: 'id ASC');
    return result.map((row) => DepartmentModel.fromMap(row)).toList();
  }


  Future<List<DoctorModel>> getDoctorsByDepartment(int departmentId) async {
    final db = await database;
    final result = await db.query(
      'doctors',
      where: 'department_id = ?',
      whereArgs: [departmentId],
      orderBy: 'id ASC',
    );
    return result.map((row) => DoctorModel.fromMap(row)).toList();
  }

  Future<List<DoctorModel>> getTopDoctors() async {
    final db = await database;
    final result = await db.query('doctors', orderBy: 'rating DESC, id ASC');
    return result.map((row) => DoctorModel.fromMap(row)).toList();
  }

  Future<List<DoctorModel>> searchDoctors(String query) async {
    final db = await database;
    final like = '%$query%';
    final result = await db.rawQuery('''
      SELECT d.* FROM doctors d
      JOIN departments dep ON d.department_id = dep.id
      WHERE d.name LIKE ? OR d.specialty LIKE ? OR dep.name LIKE ?
      ORDER BY d.rating DESC
    ''', [like, like, like]);
    return result.map((row) => DoctorModel.fromMap(row)).toList();
  }


  Future<int> insertAppointment(AppointmentModel appointment) async {
    final db = await database;
    return await db.insert('appointments', appointment.toMap());
  }

  Future<List<AppointmentModel>> getAppointmentsByUser(int userId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT a.id, a.user_id, a.doctor_id, a.appointment_date,
             a.appointment_time, a.status,
             d.name AS doctor_name,
             d.image AS doctor_image,
             d.specialty AS doctor_specialty,
             d.experience AS doctor_experience,
             d.rating AS doctor_rating,
             d.price AS doctor_price,
             d.department_id AS department_id,
             dep.name AS department_name
      FROM appointments a
      JOIN doctors d ON a.doctor_id = d.id
      JOIN departments dep ON d.department_id = dep.id
      WHERE a.user_id = ?
      ORDER BY a.appointment_date ASC, a.appointment_time ASC
    ''', [userId]);
    return result.map((row) => AppointmentModel.fromMap(row)).toList();
  }

  Future<int> updateAppointmentStatus(int appointmentId, String status) async {
    final db = await database;
    return await db.update(
      'appointments',
      {'status': status},
      where: 'id = ?',
      whereArgs: [appointmentId],
    );
  }

  Future<int> updateAppointmentDateTime(
      int appointmentId, String date, String time) async {
    final db = await database;
    return await db.update(
      'appointments',
      {'appointment_date': date, 'appointment_time': time},
      where: 'id = ?',
      whereArgs: [appointmentId],
    );
  }


  Future<List<DoctorModel>> getFavoriteDoctors(int userId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT d.* FROM favorites f
      JOIN doctors d ON f.doctor_id = d.id
      WHERE f.user_id = ?
      ORDER BY f.id DESC
    ''', [userId]);
    return result.map((row) => DoctorModel.fromMap(row)).toList();
  }

  Future<void> addFavorite(int userId, int doctorId) async {
    final db = await database;
    await db.insert(
      'favorites',
      {'user_id': userId, 'doctor_id': doctorId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(int userId, int doctorId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'user_id = ? AND doctor_id = ?',
      whereArgs: [userId, doctorId],
    );
  }


  Future<List<ReviewModel>> getReviews(int doctorId) async {
    final db = await database;
    final result = await db.query(
      'reviews',
      where: 'doctor_id = ?',
      whereArgs: [doctorId],
      orderBy: 'created_at DESC',
    );
    return result.map((row) => ReviewModel.fromMap(row)).toList();
  }

  Future<double> addReview(ReviewModel review) async {
    final db = await database;

    final doctorRow = await db.query('doctors',
        columns: ['rating'], where: 'id = ?', whereArgs: [review.doctorId]);
    final countRow = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM reviews WHERE doctor_id = ?',
        [review.doctorId]);

    final oldRating = (doctorRow.first['rating'] as num?)?.toDouble() ?? 0;
    final count = (countRow.first['c'] as num?)?.toInt() ?? 0;

    await db.insert('reviews', review.toMap());

    final newRating =
        (((oldRating * count) + review.rating) / (count + 1) * 10).round() / 10;
    await db.update('doctors', {'rating': newRating},
        where: 'id = ?', whereArgs: [review.doctorId]);
    return newRating;
  }


  Future<List<ConversationModel>> getConversations(int userId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT d.*,
        (SELECT m.text FROM messages m
           WHERE m.user_id = ? AND m.doctor_id = d.id
           ORDER BY m.id DESC LIMIT 1) AS last_message,
        (SELECT m.created_at FROM messages m
           WHERE m.user_id = ? AND m.doctor_id = d.id
           ORDER BY m.id DESC LIMIT 1) AS last_time,
        (SELECT COUNT(*) FROM messages m
           WHERE m.user_id = ? AND m.doctor_id = d.id
           AND m.sender = 'doctor' AND m.is_read = 0) AS unread
      FROM doctors d
      WHERE d.id IN (
        SELECT doctor_id FROM appointments WHERE user_id = ?
        UNION
        SELECT doctor_id FROM messages WHERE user_id = ?
      )
      ORDER BY last_time DESC
    ''', [userId, userId, userId, userId, userId]);
    return result.map((row) => ConversationModel.fromMap(row)).toList();
  }

  Future<List<MessageModel>> getMessages(int userId, int doctorId) async {
    final db = await database;
    final result = await db.query(
      'messages',
      where: 'user_id = ? AND doctor_id = ?',
      whereArgs: [userId, doctorId],
      orderBy: 'id ASC',
    );
    return result.map((row) => MessageModel.fromMap(row)).toList();
  }

  Future<int> insertMessage(MessageModel message) async {
    final db = await database;
    return await db.insert('messages', message.toMap());
  }

  Future<void> markMessagesRead(int userId, int doctorId) async {
    final db = await database;
    await db.update(
      'messages',
      {'is_read': 1},
      where: 'user_id = ? AND doctor_id = ? AND sender = ?',
      whereArgs: [userId, doctorId, MessageModel.senderDoctor],
    );
  }


  Future<int> insertNotification(NotificationModel notification) async {
    final db = await database;
    return await db.insert('notifications', notification.toMap());
  }

  Future<List<NotificationModel>> getNotifications(int userId) async {
    final db = await database;
    final result = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return result.map((row) => NotificationModel.fromMap(row)).toList();
  }

  Future<void> markNotificationsRead(int userId) async {
    final db = await database;
    await db.update('notifications', {'is_read': 1},
        where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<void> clearNotifications(int userId) async {
    final db = await database;
    await db.delete('notifications', where: 'user_id = ?', whereArgs: [userId]);
  }


  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query('settings',
        where: 'key = ?', whereArgs: [key], limit: 1);
    if (result.isEmpty) return null;
    return result.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
