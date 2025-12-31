import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Task {
  final int? id;
  final String title;
  final String description;
  final Color color;
  final String assignee;
  final DateTime dateStart;
  final DateTime dateEnd;
  final TimeOfDay timeStart;
  final TimeOfDay timeEnd;
  final bool periodic;
  final int dayOff;
  final bool completed;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.color,
    required this.assignee,
    required this.dateStart,
    required this.dateEnd,
    required this.timeStart,
    required this.timeEnd,
    required this.periodic,
    required this.dayOff,
    required this.completed,
  });

  Task copyWith({
    String? title,
    String? description,
    Color? color,
    String? assignee,
    DateTime? dateStart,
    DateTime? dateEnd,
    TimeOfDay? timeStart,
    TimeOfDay? timeEnd,
    bool? periodic,
    int? dayOff,
    bool? completed,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      color: color ?? this.color,
      assignee: assignee ?? this.assignee,
      dateStart: dateStart ?? this.dateStart,
      dateEnd: dateEnd ?? this.dateEnd,
      timeStart: timeStart ?? this.timeStart,
      timeEnd: timeEnd ?? this.timeEnd,
      periodic: periodic ?? this.periodic,
      dayOff: dayOff ?? this.dayOff,
      completed: completed ?? this.completed,
    );
  }
 //lấy giá trị từ map để tạo đối tượng task
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],  // lấy giá trị cột id từ map và gán vào đối tượng
      title: map['title'],
      description: map['description'],
      color: Color(map['color']),
      assignee: map['assignee'],
      dateStart: DateTime.parse(map['dateStart']),
      dateEnd: DateTime.parse(map['dateEnd']),
      timeStart: TimeOfDay.fromDateTime(DateTime.parse(map['timeStart'])),
      timeEnd: TimeOfDay.fromDateTime(DateTime.parse(map['timeEnd'])),
      periodic: map['periodic'] == 1,
      dayOff: map['dayOff'],
      completed: map['completed'] == 1,
    );
  }
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final formattedTime =
        DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('HH:mm')
        .format(formattedTime);
  }

  // Chuyển đối tượng Task thành Map để lưu vào cơ sở dữ liệu
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'color': color.value,
      'assignee': assignee,
      'dateStart': dateStart.toIso8601String(),
      'dateEnd': dateEnd.toIso8601String(),
      'timeStart': _formatTime(timeStart),
      'timeEnd': _formatTime(timeEnd),
      'periodic': periodic ? 1 : 0,
      'dayOff': dayOff,
      'completed': completed ? 1 : 0,
    };
  }
}
