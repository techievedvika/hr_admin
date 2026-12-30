import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  // ------------------------
  // SINGLETON INSTANCE
  // ------------------------
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  // ------------------------
  // DATABASE GETTER
  // ------------------------
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // ------------------------
  // INITIALIZE DATABASE
  // ------------------------
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'tour_database.db');

    return await openDatabase(path, version: 3, onCreate: _onCreate);
  }

  // ------------------------
  // CREATE TABLES
  // ------------------------
  Future _onCreate(Database db, int version) async {
    // Tours table
    await db.execute('''
      CREATE TABLE tours (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tour_id TEXT,
        school_name TEXT
      )
    ''');

    // School enrollments table
    await db.execute('''
      CREATE TABLE school_enrollments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tourId TEXT,
        school TEXT,
        enrolmentData TEXT,
        remarks TEXT,
        registerImage TEXT,
        createdAt TEXT,
        office TEXT,
        submittedBy TEXT
      )
    ''');

    // Cab meter tracing table
    await db.execute('''
      CREATE TABLE cab_meter_tracing (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_num TEXT,
        driver_name TEXT,
        status TEXT,
        place_visit TEXT,
        image TEXT,
        meter_reading TEXT,
        office TEXT,
        tour_id TEXT,
        user_id TEXT,
        created_at TEXT,
        remarks TEXT,
        version TEXT
      )
    ''');

    await db.execute('''
       CREATE TABLE IF NOT EXISTS inPersonQuantitative (
       id INTEGER PRIMARY KEY AUTOINCREMENT,
      tourId TEXT,
      school TEXT,
      udicevalue TEXT,
      correct_udice TEXT,
      imgpath TEXT,
      no_enrolled TEXT,
      timetable_available TEXT,
      class_scheduled TEXT,
      remarks_scheduling TEXT,
      admin_appointed TEXT,
      admin_trained TEXT,
      admin_name TEXT,
      admin_phone TEXT,
      sub_teacher_trained TEXT,
      teacher_ids TEXT,
      no_staff TEXT,
      training_pic TEXT,
      specifyOtherTopics TEXT,
      practical_demo TEXT,
      reason_demo TEXT,
      comments_capacity TEXT,
      children_comfortable TEXT,
      children_understand TEXT,
      post_test TEXT,
      resolved_doubts TEXT,
      logs_filled TEXT,
      filled_correctly TEXT,
      send_report TEXT,
      app_installed TEXT,
      data_synced TEXT,
      last_syncedDate TEXT,
      lib_timetable TEXT,
      timetable_followed TEXT,
      registered_updated TEXT,
      observation_comment TEXT,
      topicsCoveredInTraining TEXT,
      is_refresher_conduct TEXT,
      participant_name TEXT,
      major_issue TEXT,
      created_at TEXT,
      submitted_by TEXT,
      unique_id TEXT,
      office TEXT


   
    
    
);


''');



  }

  // ------------------------
  // INSERTION METHODS
  // ------------------------

  /// Insert a tour into [tours] table
  Future<void> insertTourId(String tourId, String schoolName) async {
    final db = await database;
    await db.insert('tours', {
      'tour_id': tourId,
      'school_name': schoolName,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Insert school enrollment into [school_enrollments] table
  Future<void> insertSchoolEnrollment({
    required String tourId,
    required String schoolName,
    required List<String> imagePaths,
    required String enrollmentData,
    required String office,
    required String remarks,
    required String submittedBy,
  }) async {
    final db = await database;
    final currentDate = DateTime.now().toIso8601String().split('T')[0];

    await db.insert('school_enrollments', {
      'tourId': tourId,
      'school': schoolName,
      'registerImage': imagePaths.join(','), // CSV format
      'enrolmentData': enrollmentData,
      'office': office,
      'remarks': remarks,
      'createdAt': currentDate,
      'submittedBy': submittedBy,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Insert cab meter tracing into [cab_meter_tracing] table
  Future<void> insertCabMeterTracing({
    required String tourId,
    required List<String> imagePaths,
    required String office,
    required String remarks,
    required String submittedBy,
    required String vehicleNo,
    required String status,
    required String driverName,
    required String version,
    required String placeVisit,
    required String meterReading,
  }) async {
    final db = await database;
    final currentDate = DateTime.now().toIso8601String().split('T')[0];

    await db.insert('cab_meter_tracing', {
      'tour_id': tourId,
      'vehicle_num': vehicleNo,
      'status': status,
      'driver_name': driverName,
      'place_visit': placeVisit,
      'image': imagePaths.join(','), // CSV format
      'office': office,
      'version': version,
      'meter_reading': meterReading,
      'remarks': remarks,
      'user_id': submittedBy,
      'created_at': currentDate,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }


  Future<void> insertInPersonQuantitative({
    required String tourId,
    required String school,
    required String udicevalue,
    required String correctUdice,
    required String imgpath,
    required String noEnrolled,
    required String timetableAvailable,
    required String classScheduled,
    required String remarksScheduling,
    required String adminAppointed,
    required String adminTrained,
    required String adminName,
    required String adminPhone,
    required String subTeacherTrained,
    required String teacherIds,
    required String noStaff,
    required String participantName,
    required String trainingPic,
    required String topicsCoveredInTraining,
    required String specifyOtherTopics,
    required String practicalDemo,
    required String reasonDemo,
    required String majorIssue,
    required String commentsCapacity,
    required String childrenComfortable,
    required String childrenUnderstand,
    required String postTest,
    required String resolvedDoubts,
    required String logsFilled,
    required String filledCorrectly,
    required String sendReport,
    required String appInstalled,
    required String dataSynced,
    required String lastSyncedDate,
    required String libTimetable,
    required String timetableFollowed,
    required String registeredUpdated,
    required String observationComment,
    required String isRefresherConduct,
    required String submittedBy,
    required String uniqueId,
    required String office,
  }) async {
    final db = await database;
    final currentDate = DateTime.now().toIso8601String().split('T')[0];

    await db.insert(
      'inPersonQuantitative',
      {
        'tourId': tourId,
        'school': school,
        'udicevalue': udicevalue,
        'correct_udice': correctUdice,
        'imgpath': imgpath,
        'no_enrolled': noEnrolled,
        'timetable_available': timetableAvailable,
        'class_scheduled': classScheduled,
        'remarks_scheduling': remarksScheduling,
        'admin_appointed': adminAppointed,
        'admin_trained': adminTrained,
        'admin_name': adminName,
        'admin_phone': adminPhone,
        'sub_teacher_trained': subTeacherTrained,
        'teacher_ids': teacherIds,
        'no_staff': noStaff,
        'training_pic': trainingPic,
        'specifyOtherTopics': specifyOtherTopics,
        'practical_demo': practicalDemo,
        'reason_demo': reasonDemo,
        'comments_capacity': commentsCapacity,
        'children_comfortable': childrenComfortable,
        'children_understand': childrenUnderstand,
        'post_test': postTest,
        'resolved_doubts': resolvedDoubts,
        'logs_filled': logsFilled,
        'filled_correctly': filledCorrectly,
        'send_report': sendReport,
        'app_installed': appInstalled,
        'data_synced': dataSynced,
        'last_syncedDate': lastSyncedDate,
        'lib_timetable': libTimetable,
        'timetable_followed': timetableFollowed,
        'registered_updated': registeredUpdated,
        'observation_comment': observationComment,
        'topicsCoveredInTraining': topicsCoveredInTraining,
        'is_refresher_conduct': isRefresherConduct,
        'participant_name': participantName,
        'major_issue': majorIssue,
        'created_at': currentDate,
        'submitted_by': submittedBy,
        'unique_id': uniqueId,
        'office': office,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }



  // ------------------------
  // FETCH METHODS
  // ------------------------

  /// Get all unique tour IDs from [tours] table
  Future<List<String>> getAllTourIds() async {
    final db = await database;
    final res = await db.rawQuery(
      'SELECT DISTINCT tour_id FROM tours ORDER BY tour_id',
    );
    return res.map((e) => e['tour_id'].toString()).toList();
  }

  /// Get all schools for a given tourId from [tours] table
  Future<List<String>> getSchoolsByTour(String tourId) async {
    final db = await database;
    final res = await db.query(
      'tours',
      where: 'tour_id = ?',
      whereArgs: [tourId],
    );
    return res.map((e) => e['school_name'].toString()).toList();
  }

  /// Get all saved school enrollments from [school_enrollments] table
  Future<List<Map<String, dynamic>>> getAllSchoolEnrollments() async {
    final db = await database;
    final res = await db.query('school_enrollments', orderBy: 'createdAt DESC');
    return res;
  }

  /// Get all saved cab meter tracing data from [cab_meter_tracing] table
  Future<List<Map<String, dynamic>>> getAllCabMeterTracing() async {
    final db = await database;
    final res = await db.query('cab_meter_tracing', orderBy: 'created_at DESC');
    return res;
  }

  Future<List<Map<String, dynamic>>> getAllInPersonQuantitative() async {
    final db = await database;
    final res = await db.query('inPersonQuantitative', orderBy: 'created_at DESC');
    return res;
  }

  // ------------------------
  // DELETE METHODS
  // ------------------------

  /// Delete all records from [tours] table
  Future<void> deleteAllTours() async {
    final db = await database;
    await db.delete('tours');
  }

  /// Delete a school enrollment by ID from [school_enrollments] table
  Future<void> deleteSchoolEnrollment(int id) async {
    final db = await database;
    await db.delete('school_enrollments', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete a cab meter tracing by ID from [cab_meter_tracing] table
  Future<void> deleteCabMeterTracing(int id) async {
    final db = await database;
    await db.delete('cab_meter_tracing', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteInPersonQuantitative(int id) async {
    final db = await database;
    await db.delete('inPersonQuantitative', where: 'id = ?', whereArgs: [id]);
  }
}
