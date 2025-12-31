import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderProvider extends ChangeNotifier {
  bool _autoReminderEnabled = false;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  bool get autoReminderEnabled => _autoReminderEnabled;

  ReminderProvider() {
    _loadFromPrefs();
    _initializeNotifications();
  }

  // Khởi tạo thông báo
  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  // Lưu trạng thái bật/tắt thông báo vào SharedPreferences
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _autoReminderEnabled = prefs.getBool('autoReminder') ?? false;
    notifyListeners();
  }

  // Cập nhật trạng thái thông báo
  Future<void> setAutoReminder(bool value) async {
    _autoReminderEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoReminder', value);
    notifyListeners();
  }

  // Gửi thông báo khi tác vụ bắt đầu hoặc kết thúc (Cập nhật với taskId)
  Future<void> showReminderNotification(String taskTitle, int taskId) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'your_channel_id', 
      'your_channel_name', 
      importance: Importance.high, 
      priority: Priority.high,
      ticker: 'ticker'
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    
    // Sử dụng taskId làm ID cho mỗi thông báo để tránh ghi đè
    await _flutterLocalNotificationsPlugin.show(
      taskId,  // Sử dụng ID của task
      'Task Reminder',
      taskTitle,
      platformChannelSpecifics,
    );
  }
}
