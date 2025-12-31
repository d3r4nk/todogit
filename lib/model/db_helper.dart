import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:to_do_app/model/task.dart';

class DBHelper {
  static Database? _database;
  static const String dbName = 'task.db';
  static const String TABLE_NAME = 'tasks';
  static const String COLUMN_ID = 'id';
  static const String COLUMN_TITLE = 'title';
  static const String COLUMN_DESCRIPTION = 'description';
  static const String COLUMN_COLOR = 'color';
  static const String COLUMN_ASSIGNEE = 'assignee';
  static const String COLUMN_DATE_START = 'dateStart';
  static const String COLUMN_DATE_END = 'dateEnd';
  static const String COLUMN_TIME_START = 'timeStart';
  static const String COLUMN_TIME_END = 'timeEnd';
  static const String COLUMN_PERIODIC = 'periodic';
  static const String COLUMN_DAY_OFF = 'dayOff';
  static String COLUMN_COMPLETED = 'completed';
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();
// mở db rồi khởi tạo
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    } else {
      _database = await _initDatabase();
      return _database!;
    }
  }

//khởi tạo database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), dbName);

    return openDatabase(
      path,
      onCreate: (db, version) {
        // Tạo bảng
        return db.execute('''
          CREATE TABLE $TABLE_NAME (
            $COLUMN_ID INTEGER PRIMARY KEY AUTOINCREMENT,
            $COLUMN_TITLE TEXT,
            $COLUMN_DESCRIPTION TEXT,
            $COLUMN_COLOR TEXT,
            $COLUMN_ASSIGNEE TEXT,
            $COLUMN_DATE_START TEXT,
            $COLUMN_DATE_END TEXT,
            $COLUMN_TIME_START TEXT,
            $COLUMN_TIME_END TEXT,
            $COLUMN_PERIODIC INTEGER,
            $COLUMN_DAY_OFF INTEGER,
            $COLUMN_COMPLETED INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // xử lý thay đổi lược đồ trong bảng
        if (oldVersion < 2) {
          //thêm cột complete vào
          await db.execute('''
            ALTER TABLE $TABLE_NAME ADD COLUMN $COLUMN_COMPLETED INTEGER NOT NULL DEFAULT 0
          ''');
        }
      },
      version:
          2, // tăng phiên bản để sử dụng cho onCreate() và onUpgrade() và để hệ thống biết csdl có thay đổi
    );
  }

  //thêm task
  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert(TABLE_NAME, _taskToMap(task));
  }

//coi danh sách task
  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(TABLE_NAME);
    return List.generate(maps.length, (i) {
      return Task(
        id: maps[i][COLUMN_ID],
        title: maps[i][COLUMN_TITLE],
        description: maps[i][COLUMN_DESCRIPTION],
        color: _colorFromString(maps[i][COLUMN_COLOR]),
        assignee: maps[i][COLUMN_ASSIGNEE],
        dateStart: DateTime.parse(maps[i][COLUMN_DATE_START]),
        dateEnd: DateTime.parse(maps[i][COLUMN_DATE_END]),
        timeStart: _timeFromString(maps[i][COLUMN_TIME_START]),
        timeEnd: _timeFromString(maps[i][COLUMN_TIME_END]),
        periodic: maps[i][COLUMN_PERIODIC] == 1,
        dayOff: maps[i][COLUMN_DAY_OFF],
        completed: maps[i][COLUMN_COMPLETED] == 1,
      );
    });
  }

//cập nhật task đang tồn tại
  Future<int> updateTask(Task task) async {
    final db = await database;
    if (task.id != null) {
      return await db.update(
        TABLE_NAME,
        task.toMap(),
        where: '$COLUMN_ID = ?',
        whereArgs: [task.id],
      );
    }
    return 0;
  }

  // xóa task qua id
  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete(
      TABLE_NAME,
      where: '$COLUMN_ID = ?',
      whereArgs: [id],
    );
  }

  // chuyển task thành map
  Map<String, dynamic> _taskToMap(Task task) {
    final map = {
      COLUMN_ID: task.id,
      COLUMN_TITLE: task.title,
      COLUMN_DESCRIPTION: task.description,
      COLUMN_COLOR: task.color.toARGB32().toString(),
      COLUMN_ASSIGNEE: task.assignee,
      COLUMN_DATE_START: task.dateStart.toIso8601String(),
      COLUMN_DATE_END: task.dateEnd.toIso8601String(),
      COLUMN_TIME_START: formatTimeOfDay(task.timeStart),
      COLUMN_TIME_END: formatTimeOfDay(task.timeEnd),
      COLUMN_PERIODIC: task.periodic ? 1 : 0,
      COLUMN_DAY_OFF: task.dayOff,
      COLUMN_COMPLETED: task.completed ? 1 : 0,
    };
    if (task.id != null) {
      map[COLUMN_ID] = task.id as Object;
    }
    return map;
  }

  // định dạng lại kiểu dữ liệu ngày
  String formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour;
    final minute = timeOfDay.minute;
    final formattedHour = (hour % 12 == 0) ? 12 : hour % 12; // 12-hour format
    final period = hour >= 12 ? 'PM' : 'AM';
    return '$formattedHour:${minute.toString().padLeft(2, '0')} $period';
  }

  //chuyển định dạng màu thành string để tránh lỗi
  Color _colorFromString(String colorString) {
    return Color(int.parse(colorString));
  }

  //chuyển định dạng time thành string
  TimeOfDay _timeFromString(String timeString) {
    // Tách giờ và phút từ chuỗi, và loại bỏ AM/PM nếu có
    final timeParts = timeString.split(':');
    final hourMin = timeParts[0].trim(); // Lấy giờ
    final minute = timeParts[1].split(' ')[0].trim(); // Lấy phút, loại bỏ AM/PM

    // Xử lý giờ AM/PM
    int hour = int.parse(hourMin);
    if (timeString.contains("PM") && hour != 12) {
      hour += 12; // Chuyển đổi giờ PM (12 PM là 12, còn lại cộng thêm 12)
    } else if (timeString.contains("AM") && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: int.parse(minute));
  }
}
