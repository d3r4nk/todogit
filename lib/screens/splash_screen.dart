import 'package:flutter/material.dart';
import 'package:to_do_app/model/db_helper.dart';
import 'package:to_do_app/model/task.dart';
import 'home_screen.dart';
import 'package:to_do_app/services/local_notification_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _startAnimation();
    _initializeApp();
  }

  // Khởi tạo hiệu ứng fade
  void _startAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.forward();
  }

  // Khởi tạo app, yêu cầu quyền thông báo và khởi tạo các dịch vụ
  Future<void> _initializeApp() async {
    // Khởi tạo dịch vụ thông báo
    await LocalNotificationService.initialize();

    // Lấy danh sách task từ cơ sở dữ liệu
    List<Task> tasks = await DBHelper.instance.getAllTasks();
    await Future.delayed(const Duration(seconds: 2));
    
    // Điều hướng đến màn hình chính
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => HomeScreen(initialTasks: tasks)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FlutterLogo(size: 100),
              SizedBox(height: 20),
              Text(
                'ToDo Calendar App',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
