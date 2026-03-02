import 'dart:async';
import 'package:path/path.dart';
import 'package:shared/shared.dart';
import 'package:sqflite/sqflite.dart';
import '../models/mood_record.dart';

import '../models/feedback_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('tree_hole.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 9, // Bump to 9 for Mood Tree
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY'; // record_id is PK
    const textType = 'TEXT';
    const boolType = 'INTEGER'; // 0 or 1
    const intType = 'INTEGER';
    const timeType = 'TEXT'; // ISO8601 String

    await db.execute('''
CREATE TABLE mood_records ( 
  record_id $idType, 
  device_id $textType NOT NULL,
  record_content $textType NOT NULL,
  record_mode $textType NOT NULL,
  mood_tag $textType NOT NULL,
  core_mood $textType NOT NULL,
  echo_switch $boolType NOT NULL,
  create_time $timeType NOT NULL,
  update_time $timeType,
  is_delete $boolType NOT NULL,
  is_public $boolType DEFAULT 0,
  like_count $intType DEFAULT 0
  )
''');

    // Create Feedback Table
    await db.execute('''
CREATE TABLE feedback_records (
  id $idType,
  content $textType NOT NULL,
  type $textType NOT NULL,
  status $textType NOT NULL,
  admin_reply $textType,
  create_time $timeType NOT NULL,
  update_time $timeType
  )
''');

    // Create CheckIn Table
    await db.execute('''
CREATE TABLE check_in_records (
  date_id $textType PRIMARY KEY,
  create_time $timeType NOT NULL
  )
''');

    // Create Wooden Fish Stats Table
    await db.execute('''
CREATE TABLE wooden_fish_stats (
  date_id $textType PRIMARY KEY,
  count $intType DEFAULT 0,
  update_time $timeType NOT NULL
  )
''');

    // Create App Settings Table
    await db.execute('''
CREATE TABLE app_settings (
  key $textType PRIMARY KEY,
  value $textType
  )
''');

    // Create Cloud Letter Table
    await db.execute('''
CREATE TABLE cloud_letter (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  content $textType NOT NULL,
  title $textType DEFAULT '写给未来的自己',
  create_time $timeType NOT NULL,
  deliver_time $timeType NOT NULL,
  status $intType NOT NULL DEFAULT 0,
  is_deleted $intType NOT NULL DEFAULT 0
  )
''');

    // Create Mood Tree Nodes Table
    await db.execute('''
CREATE TABLE mood_tree_nodes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  node_type $textType NOT NULL, -- leaf, flower, fruit, trunk
  mood_type $textType NOT NULL, -- happy, calm, low, tired
  create_time $timeType NOT NULL,
  growth_stage $intType DEFAULT 0, -- 0: sprout, 1: growing, 2: mature
  position_x $textType, -- Stored as string for flexibility
  position_y $textType,
  linked_record_id $textType -- Optional: link to a specific mood record
  )
''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // ... existing migration ...
      // Check if columns exist to prevent errors if already added (partial migration)
      var columns = await db.rawQuery('PRAGMA table_info(mood_records)');
      var hasIsPublic = columns.any((c) => c['name'] == 'is_public');
      var hasLikeCount = columns.any((c) => c['name'] == 'like_count');

      if (!hasIsPublic) {
        await db.execute(
            'ALTER TABLE mood_records ADD COLUMN is_public INTEGER DEFAULT 0');
      }
      if (!hasLikeCount) {
        await db.execute(
            'ALTER TABLE mood_records ADD COLUMN like_count INTEGER DEFAULT 0');
      }
    }

    // Migration for Version 4 (Add Feedback Table)
    if (oldVersion < 4) {
      await db.execute('''
CREATE TABLE feedback_records (
  id TEXT PRIMARY KEY,
  content TEXT NOT NULL,
  type TEXT NOT NULL,
  status TEXT NOT NULL,
  admin_reply TEXT,
  create_time TEXT NOT NULL,
  update_time TEXT
  )
''');
    }

    // Migration for Version 5 (Add CheckIn Table)
    if (oldVersion < 5) {
      await db.execute('''
CREATE TABLE check_in_records (
  date_id TEXT PRIMARY KEY,
  create_time TEXT NOT NULL
  )
''');
    }

    // Migration for Version 6 (Add Wooden Fish Stats)
    if (oldVersion < 6) {
      await db.execute('''
CREATE TABLE wooden_fish_stats (
  date_id TEXT PRIMARY KEY,
  count INTEGER DEFAULT 0,
  update_time TEXT NOT NULL
  )
''');
    }

    // Migration for Version 7 (Add App Settings Table)
    if (oldVersion < 7) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
    }

    // Migration for Version 8 (Add Cloud Letter Table)
    if (oldVersion < 8) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS cloud_letter (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        title TEXT DEFAULT '写给未来的自己',
        create_time TEXT NOT NULL,
        deliver_time TEXT NOT NULL,
        status INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
      ''');
    }

    // Migration for Version 9 (Add Mood Tree Nodes Table)
    if (oldVersion < 9) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS mood_tree_nodes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        node_type TEXT NOT NULL,
        mood_type TEXT NOT NULL,
        create_time TEXT NOT NULL,
        growth_stage INTEGER DEFAULT 0,
        position_x TEXT,
        position_y TEXT,
        linked_record_id TEXT
      )
      ''');
    }
  }

  Future<void> create(MoodRecord record) async {
    final db = await instance.database;
    final map = record.toMap();
    // Encrypt content before saving
    // Local storage policy: Encrypt sensitive content 'record_content'
    // 'create_time', 'mood_tag', 'core_mood' kept plain for local indexing/stats performance
    map['record_content'] =
        await EncryptionHelper.instance.encryptContent(record.recordContent);
    await db.insert('mood_records', map);
  }

  Future<MoodRecord> readRecord(String id) async {
    final db = await instance.database;

    final maps = await db.query(
      'mood_records',
      columns: null, // Select all columns
      where: 'record_id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return _mapToRecord(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<MoodRecord>> readRecords({int limit = 10, int offset = 0}) async {
    final db = await instance.database;

    const orderBy = 'create_time DESC';
    // Only return records that are not deleted
    final result = await db.query(
      'mood_records',
      where: 'is_delete = ?',
      whereArgs: [0],
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );

    // Optimize: Decrypt in parallel
    // If list is small (20), Future.wait is fine.
    // If very large, should be careful, but here we paginate.
    final futures = result.map((map) => _mapToRecord(map));
    return await Future.wait(futures);
  }

  Future<List<MoodRecord>> readAllRecords() async {
    final db = await instance.database;

    const orderBy = 'create_time DESC';
    // Only return records that are not deleted
    final result = await db.query('mood_records',
        where: 'is_delete = ?', whereArgs: [0], orderBy: orderBy);

    // Decrypt all records
    // Note: For large datasets, this should be paginated or optimized.
    // Given the current scope (personal diary), loading all is acceptable for now.
    final List<MoodRecord> records = [];
    for (var map in result) {
      records.add(await _mapToRecord(map));
    }
    return records;
  }

  Future<MoodRecord> _mapToRecord(Map<String, dynamic> map) async {
    // Decrypt content
    final encryptedContent = map['record_content'] as String;
    final decryptedContent =
        await EncryptionHelper.instance.decryptContent(encryptedContent);

    // Create new map with decrypted content to pass to fromMap
    final newMap = Map<String, dynamic>.from(map);
    newMap['record_content'] = decryptedContent;

    return MoodRecord.fromMap(newMap);
  }

  Future<int> update(MoodRecord record) async {
    final db = await instance.database;
    final map = record.toMap();
    // Encrypt content before update
    map['record_content'] =
        await EncryptionHelper.instance.encryptContent(record.recordContent);

    return db.update(
      'mood_records',
      map,
      where: 'record_id = ?',
      whereArgs: [record.recordId],
    );
  }

  // Soft delete
  Future<int> delete(String id) async {
    final db = await instance.database;

    return await db.update(
      'mood_records',
      {'is_delete': 1},
      where: 'record_id = ?',
      whereArgs: [id],
    );
  }

  // Hard delete (for debug or privacy clear)
  Future<int> hardDelete(String id) async {
    final db = await instance.database;
    return await db.delete(
      'mood_records',
      where: 'record_id = ?',
      whereArgs: [id],
    );
  }

  // Cloud Letter Methods
  Future<int> insertLetter(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('cloud_letter', row);
  }

  Future<List<Map<String, dynamic>>> queryLetters({int? status}) async {
    final db = await instance.database;
    String where = 'is_deleted = 0';
    List<dynamic> whereArgs = [];

    if (status != null) {
      where += ' AND status = ?';
      whereArgs.add(status);
    }

    return await db.query(
      'cloud_letter',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'create_time DESC',
    );
  }

  Future<Map<String, dynamic>?> queryLetter(int id) async {
    final db = await instance.database;
    final result = await db.query(
      'cloud_letter',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> updateLetterStatus(int id, int status) async {
    final db = await instance.database;
    return await db.update(
      'cloud_letter',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteLetter(int id) async {
    final db = await instance.database;
    return await db.update(
      'cloud_letter',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getLastLetterId() async {
    final db = await instance.database;
    final result = await db
        .rawQuery('SELECT seq FROM sqlite_sequence WHERE name="cloud_letter"');
    if (result.isNotEmpty) {
      return result.first['seq'] as int;
    }
    return 0;
  }

  Future<void> clearAllData() async {
    final db = await instance.database;
    await db.delete('mood_records');
    await db.delete('check_in_records');
    await db.delete('feedback_records');
    await db.delete('cloud_letter');
  }

  // Feedback Methods
  Future<void> createFeedback(FeedbackRecord record) async {
    final db = await instance.database;
    await db.insert('feedback_records', record.toMap());
  }

  Future<List<FeedbackRecord>> readFeedbacks() async {
    final db = await instance.database;
    final result =
        await db.query('feedback_records', orderBy: 'create_time DESC');
    return result.map((json) => FeedbackRecord.fromMap(json)).toList();
  }

  Future<void> updateFeedback(FeedbackRecord record) async {
    final db = await instance.database;
    await db.update(
      'feedback_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // Check-In Methods
  Future<void> checkIn(DateTime date) async {
    final db = await instance.database;
    final dateId = '${date.year}-${date.month}-${date.day}';

    // Check if already checked in
    final exists = await db.query(
      'check_in_records',
      where: 'date_id = ?',
      whereArgs: [dateId],
    );

    if (exists.isEmpty) {
      await db.insert('check_in_records', {
        'date_id': dateId,
        'create_time': date.toIso8601String(),
      });
    }
  }

  Future<bool> hasCheckedIn(DateTime date) async {
    final db = await instance.database;
    final dateId = '${date.year}-${date.month}-${date.day}';
    final result = await db.query(
      'check_in_records',
      where: 'date_id = ?',
      whereArgs: [dateId],
    );
    return result.isNotEmpty;
  }

  Future<List<String>> getCheckInDates() async {
    final db = await instance.database;
    final result = await db.query('check_in_records', columns: ['date_id']);
    return result.map((e) => e['date_id'] as String).toList();
  }

  Future<int> getCurrentStreak() async {
    final dates = await getCheckInDates();
    if (dates.isEmpty) return 0;

    // Convert to DateTime and sort
    final sortedDates = dates.map((d) {
      final parts = d.split('-');
      return DateTime(
          int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    }).toList();

    sortedDates.sort((a, b) => b.compareTo(a)); // Descending

    int streak = 0;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    // Check if today is checked in
    bool isTodayChecked = sortedDates.any((d) =>
        d.year == todayDate.year &&
        d.month == todayDate.month &&
        d.day == todayDate.day);

    DateTime checkDate = todayDate;

    // If today is not checked in, we start checking from yesterday to see if the streak is still alive
    // But if we are calling this AFTER checkIn(), today should be there.
    if (!isTodayChecked) {
      // If we haven't checked in today, maybe the streak ended yesterday?
      // Or we want to know current active streak.
      // Usually "current streak" implies contiguous days ending today or yesterday.
      checkDate = todayDate.subtract(const Duration(days: 1));
    }

    // Simple loop
    while (true) {
      bool found = sortedDates.any((d) =>
          d.year == checkDate.year &&
          d.month == checkDate.month &&
          d.day == checkDate.day);

      if (found) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  // Settings Methods (Key-Value Store)
  Future<void> saveSetting(String key, String value) async {
    final db = await instance.database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await instance.database;
    final result = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );

    if (result.isNotEmpty) {
      return result.first['value'] as String;
    }
    return null;
  }

  // Wooden Fish Methods
  // Update Wooden Fish Count with specific total logic
  // This is used when we deduct points (upgrade) or just want to sync a total.
  // BUT, our table stores *daily* counts.
  // If we want to support "total merit" that can be spent, we need a different table or logic.
  // Current logic: wooden_fish_stats stores daily accumulation.
  // Total = Sum(daily).
  // If we spend points, we need to subtract.
  // Subtracting from "today" might result in negative if spent > today's gain.
  // Subtracting from random past days is weird.
  // SOLUTION: Add a separate 'wallet' table or 'total_spent' column.
  // For simplicity now: We will add a negative record to 'wooden_fish_stats' for today to represent cost.
  // This way SUM(count) will correctly reflect the balance.
  Future<void> updateWoodenFishTotal(int newTotalBalance) async {
    // Calculate current total
    final currentTotal = await getTotalWoodenFishCount();
    final diff = newTotalBalance - currentTotal;

    if (diff != 0) {
      await updateWoodenFishCount(diff);
    }
  }

  Future<void> updateWoodenFishCount(int addAmount) async {
    final db = await instance.database;
    final now = DateTime.now();
    final dateId = '${now.year}-${now.month}-${now.day}';

    // Upsert logic
    final exists = await db.query(
      'wooden_fish_stats',
      where: 'date_id = ?',
      whereArgs: [dateId],
    );

    if (exists.isNotEmpty) {
      final currentCount = exists.first['count'] as int;
      await db.update(
        'wooden_fish_stats',
        {
          'count': currentCount + addAmount,
          'update_time': now.toIso8601String(),
        },
        where: 'date_id = ?',
        whereArgs: [dateId],
      );
    } else {
      await db.insert('wooden_fish_stats', {
        'date_id': dateId,
        'count': addAmount,
        'update_time': now.toIso8601String(),
      });
    }
  }

  Future<int> getTodayWoodenFishCount() async {
    final db = await instance.database;
    final now = DateTime.now();
    final dateId = '${now.year}-${now.month}-${now.day}';

    final result = await db.query(
      'wooden_fish_stats',
      columns: ['count'],
      where: 'date_id = ?',
      whereArgs: [dateId],
    );

    if (result.isNotEmpty) {
      return result.first['count'] as int;
    }
    return 0;
  }

  // Merit System Refactor
  // 1. Total Lifetime Merit (Earnings only)
  Future<int> getLifetimeMerit() async {
    final db = await instance.database;
    // Sum only positive counts (earnings) to ignore past deductions if any
    final result = await db.rawQuery(
        'SELECT SUM(count) as total FROM wooden_fish_stats WHERE count > 0');
    if (result.isNotEmpty && result.first['total'] != null) {
      return result.first['total'] as int;
    }
    return 0;
  }

  // 2. Total Spent Merit
  Future<int> getSpentMerit() async {
    final val = await getSetting('wooden_fish_total_spent');
    return int.tryParse(val ?? '0') ?? 0;
  }

  // 3. Current Balance (Available to spend)
  Future<int> getCurrentMerit() async {
    final lifetime = await getLifetimeMerit();
    final spent = await getSpentMerit();
    return lifetime - spent;
  }

  // 4. Spend Merit
  Future<bool> spendMerit(int amount) async {
    final current = await getCurrentMerit();
    if (current < amount) return false;

    final spent = await getSpentMerit();
    await saveSetting('wooden_fish_total_spent', (spent + amount).toString());
    return true;
  }

  // 5. Earn Merit (Wrapper for updateWoodenFishCount)
  Future<void> earnMerit(int amount) async {
    await updateWoodenFishCount(amount);
  }

  // Deprecated/Legacy Aliases
  Future<int> getTotalWoodenFishCount() => getLifetimeMerit();
  Future<int> getWoodenFishCount() => getCurrentMerit(); // Now returns Balance

  Future<List<Map<String, dynamic>>> getWoodenFishHistory() async {
    final db = await instance.database;
    return await db.query(
      'wooden_fish_stats',
      orderBy: 'date_id DESC',
      limit: 30, // Last 30 days
    );
  }

  // Dev Only: Clear all tables
  Future<void> clearAllTables() async {
    final db = await instance.database;
    await db.delete('mood_records');
    await db.delete('feedback_records');
    await db.delete('check_in_records');
    await db.delete('wooden_fish_stats');
    await db.delete('app_settings');
    await db.delete('cloud_letter');
    Logger.instance.w('DatabaseHelper', 'All tables cleared (Dev Mode)');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
