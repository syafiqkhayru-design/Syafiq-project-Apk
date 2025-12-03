import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';

// ===========================================================================
// KONSTANTA
// ===========================================================================

const String databaseName = 'edulite_db.db';
const int databaseVersion = 1;

const String tableUsers = 'users';
const String tableLessons = 'lessons';
const String tableLessonContent = 'lesson_content';
const String tableQuizzes = 'quizzes';
const String tableUserProgress = 'user_progress';
const String tableQuizMetaData = 'quiz_metadata';

// ===========================================================================
// DATABASE HELPER CLASS (SINGLETON)
// ===========================================================================

class DatabaseHelper {
  static final String _databaseName = databaseName; 
  static Database? _database;
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    
    return await openDatabase(
      path,
      version: databaseVersion,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );
  }

  static Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onCreate(Database db, int version) async {
    // 1. Tabel Users
    await db.execute('''
      CREATE TABLE $tableUsers (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        full_name TEXT NOT NULL,
        points INTEGER DEFAULT 0,
        join_date TEXT
      )
    ''');
    
    // 2. Tabel Lessons (Materi Pelajaran)
    await db.execute('''
      CREATE TABLE $tableLessons (
        lesson_id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        icon_data TEXT,
        theme_color INTEGER
      )
    ''');

    // 3. Tabel LessonContent (Isi Bab/Konten)
    await db.execute('''
      CREATE TABLE $tableLessonContent (
        content_id INTEGER PRIMARY KEY, 
        lesson_id INTEGER NOT NULL,
        chapter_name TEXT NOT NULL,
        content_text TEXT,
        order_index INTEGER,
        FOREIGN KEY (lesson_id) REFERENCES $tableLessons(lesson_id) ON DELETE CASCADE
      )
    ''');

    // 4. Tabel QuizMetaData (Data Kuis: Title, Description, Color, dll.)
    await db.execute('''
      CREATE TABLE $tableQuizMetaData (
        quiz_id INTEGER PRIMARY KEY,
        lesson_id INTEGER,
        title TEXT NOT NULL,
        description TEXT,
        total_questions INTEGER DEFAULT 0,
        time_limit_seconds INTEGER DEFAULT 0,
        theme_color INTEGER,
        icon_data TEXT,
        FOREIGN KEY (lesson_id) REFERENCES $tableLessons(lesson_id) ON DELETE SET NULL
      )
    ''');
    
    // 5. Tabel Quizzes (Pertanyaan Kuis)
    await db.execute('''
      CREATE TABLE $tableQuizzes ( 
        question_id INTEGER PRIMARY KEY AUTOINCREMENT,
        quiz_metadata_id INTEGER NOT NULL,
        question_text TEXT NOT NULL,
        option_1 TEXT,
        option_2 TEXT,
        option_3 TEXT,
        option_4 TEXT,
        correct_option INTEGER,
        FOREIGN KEY (quiz_metadata_id) REFERENCES $tableQuizMetaData(quiz_id) ON DELETE CASCADE
      )
    ''');

    // 6. Tabel UserProgress (Progress Pengguna)
    await db.execute('''
      CREATE TABLE $tableUserProgress (
        progress_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        lesson_id INTEGER NOT NULL,
        is_completed INTEGER DEFAULT 0,
        last_accessed TEXT,
        score REAL DEFAULT 0.0,
        UNIQUE (user_id, lesson_id),
        FOREIGN KEY (user_id) REFERENCES $tableUsers(user_id) ON DELETE CASCADE,
        FOREIGN KEY (lesson_id) REFERENCES $tableLessons(lesson_id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  // ===========================================================================
  // FUNGSI INSERT DENGAN CONFLICT ALGORITHM (UNTUK DATA AWAL)
  // ===========================================================================
  
  Future<void> insertLessonIfNotExists(
    Database db,
    int id, 
    String title, 
    String description, 
    int colorValue, 
    String iconCodePoint
  ) async {
    await db.insert(
      tableLessons, 
      {
        'lesson_id': id,
        'title': title,
        'description': description,
        'theme_color': colorValue,
        'icon_data': iconCodePoint,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, 
    );
  }

  Future<void> insertLessonContentIfNotExists(
    Database db,
    int id, 
    int lessonId, 
    String title, 
    String description, 
    int orderIndex, 
  ) async {
    await db.insert(
      tableLessonContent, 
      {
        'content_id': id,
        'lesson_id': lessonId,
        'chapter_name': title,
        'content_text': description, 
        'order_index': orderIndex,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> insertQuizMetadataIfNotExists(
    Database db,
    int id, 
    int? lessonId, 
    String title, 
    String description, 
    int totalQuestions, 
    int timeLimitSeconds, 
    int colorValue, 
    String iconCodePoint
  ) async {
    await db.insert(
      tableQuizMetaData, 
      {
        'quiz_id': id,
        'lesson_id': lessonId,
        'title': title,
        'description': description,
        'total_questions': totalQuestions,
        'time_limit_seconds': timeLimitSeconds,
        'theme_color': colorValue,
        'icon_data': iconCodePoint,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // ===========================================================================
  // FUNGSI CRUD DASAR (Contoh Lesson)
  // ===========================================================================

  Future<int> insertLesson(Map<String, dynamic> lesson) async {
    Database db = await instance.database;
    return await db.insert(tableLessons, lesson);
  }

  Future<List<Map<String, dynamic>>> getAllLessons() async {
    Database db = await instance.database;
    return await db.query(tableLessons);
  }
  
  Future<int> updateLesson(int id, Map<String, dynamic> lesson) async {
    Database db = await instance.database;
    return await db.update(
      tableLessons,
      lesson,
      where: 'lesson_id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteLesson(int id) async {
    Database db = await instance.database;
    return await db.delete(
      tableLessons,
      where: 'lesson_id = ?',
      whereArgs: [id],
    );
  }

  // ===========================================================================
  // PENGISIAN DATA AWAL (SEEDING)
  // ===========================================================================

  Future<void> _seedInitialData(Database db) async {
    // 1. Data User Dummy (Untuk login siswa1/1234)
    await db.insert(tableUsers, {
      'username': 'siswa1',
      'password_hash': '1234', 
      'full_name': 'Siswa Satu',
      'points': 450,
      'join_date': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    // 2. Data Lessons
    await insertLessonIfNotExists(db, 1, "Matematika", "Dasar-dasar aritmatika, aljabar, dan geometri.", Colors.blue.value, Icons.calculate.codePoint.toString());
    await insertLessonIfNotExists(db, 2, "IPA (Fisika)", "Mempelajari mekanika, energi, dan listrik.", Colors.orange.value, Icons.science.codePoint.toString());
    await insertLessonIfNotExists(db, 3, "Bahasa Inggris", "Tata bahasa dasar, kosa kata, dan percakapan.", Colors.green.value, Icons.language.codePoint.toString());
    await insertLessonIfNotExists(db, 4, "Sejarah", "Peradaban kuno dan sejarah Indonesia.", Colors.brown.value, Icons.account_balance.codePoint.toString());

    // 3. Data Lesson Content (Bab)
    await insertLessonContentIfNotExists(db, 1, 1, "Pecahan Dasar", "Pengertian, jenis-jenis, dan operasi hitung pecahan.", 1);
    await insertLessonContentIfNotExists(db, 2, 1, "Sistem Persamaan Linier", "Konsep variabel, substitusi, dan eliminasi.", 2);
    
    await insertLessonContentIfNotExists(db, 3, 2, "Hukum Newton tentang Gerak", "Hukum I, II, dan III Newton beserta aplikasinya.", 1);
    await insertLessonContentIfNotExists(db, 4, 2, "Energi Kinetik dan Potensial", "Rumus dan contoh energi dalam kehidupan sehari-hari.", 2);
    await insertLessonContentIfNotExists(db, 5, 2, "Dasar Listrik Statis", "Muatan listrik, konduktor, dan isolator.", 3);
    
    await insertLessonContentIfNotExists(db, 6, 3, "Tenses Dasar", "Present, Past, dan Future Tense.", 1);
    await insertLessonContentIfNotExists(db, 7, 3, "Modal Auxiliaries", "Penggunaan can, could, will, would, dll.", 2);

    // 4. Data Quizzes Metadata
    await insertQuizMetadataIfNotExists(db, 1, 1, "Kuis Pecahan & Persamaan", "Menguji bab-bab awal Matematika.", 10, 600, Colors.blue.value, Icons.calculate.codePoint.toString());
    await insertQuizMetadataIfNotExists(db, 2, 2, "Kuis Hukum Newton", "Ujian singkat tentang Hukum Gerak.", 5, 300, Colors.orange.value, Icons.science.codePoint.toString());
    await insertQuizMetadataIfNotExists(db, 3, 3, "Kuis Tenses", "Uji coba kemampuan Tenses dasar.", 8, 480, Colors.green.value, Icons.language.codePoint.toString());
    await insertQuizMetadataIfNotExists(db, 4, null, "Kuis Pengetahuan Umum", "Kuis bervariasi dari berbagai subjek.", 15, 900, Colors.purple.value, Icons.public.codePoint.toString());
    
    // 5. Contoh Pertanyaan Kuis
    await db.insert(tableQuizzes, {
      'quiz_metadata_id': 1,
      'question_text': 'Hasil dari 15 + 7 x 3 adalah...',
      'option_1': '66', 
      'option_2': '36', 
      'option_3': '48', 
      'option_4': '36',
      'correct_option': 2,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    await db.insert(tableQuizzes, {
      'quiz_metadata_id': 2,
      'question_text': 'Benda yang diam akan tetap diam. Pernyataan ini sesuai dengan Hukum Newton ke-berapa?',
      'option_1': 'Hukum I', 
      'option_2': 'Hukum II', 
      'option_3': 'Hukum III', 
      'option_4': 'Bukan dari ketiganya', 
      'correct_option': 1, 
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}