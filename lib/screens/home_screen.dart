import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:to_do_app/model/db_helper.dart';
import 'package:to_do_app/model/task.dart';
import 'package:to_do_app/services/reminder_provider.dart';
import '../constants/colors.dart';
import 'add_edit_task_screen.dart';
import 'setting_screen.dart';
import '../widgets/calendar_widgets.dart';
import '../services/display_settings_provider.dart';

class HomeScreen extends StatefulWidget {
  final List<Task> initialTasks;

  const HomeScreen({super.key, required this.initialTasks});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  List<Task> tasks = [];
  List<Task> filteredTasks = [];
  final TextEditingController _searchController = TextEditingController();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    tasks = widget.initialTasks;
    filteredTasks = widget.initialTasks;
    _filterTasks();
    _searchController.addListener(() {
      _filterTasks();
    });

    _checkTasks();
  }

  Future<void> _reloadTasks() async {
    List<Task> taskList = await DBHelper.instance.getAllTasks();
    setState(() {
      tasks = taskList;
      filteredTasks = taskList;
    });
  }

  Future<void> _checkTasks() async {
    final now = DateTime.now();
    final reminderProvider =
        Provider.of<ReminderProvider>(context, listen: false);
    for (var task in tasks) {
      if (_isTaskStartingOrEnding(task, now)) {
        if (reminderProvider.autoReminderEnabled) {
          final startDateFormatted =
              DateFormat.yMd(context.locale.toString()).format(task.dateStart);
          final endDateFormatted =
              DateFormat.yMd(context.locale.toString()).format(task.dateEnd);
          if (_isTaskStarting(task, now)) {
            final message =
                'Task: ${task.title} ($startDateFormatted) ${'has_started'.tr()}';
            reminderProvider.showReminderNotification(message, task.id!);
          } else if (_isTaskEnding(task, now)) {
            final message =
                'Task: ${task.title} ($endDateFormatted) ${'has_finished'.tr()}';
            reminderProvider.showReminderNotification(message, task.id!);
          }
        }
      }
    }
    Future.delayed(const Duration(seconds: 60), _checkTasks);
  }

  bool _isTaskStartingOrEnding(Task task, DateTime now) {
    final taskStartTime = DateTime(now.year, now.month, now.day,
        task.timeStart.hour, task.timeStart.minute);
    final taskEndTime = DateTime(
        now.year, now.month, now.day, task.timeEnd.hour, task.timeEnd.minute);

    return now.isAfter(taskStartTime.subtract(const Duration(minutes: 1))) &&
            now.isBefore(taskStartTime.add(const Duration(minutes: 1))) ||
        now.isAfter(taskEndTime.subtract(const Duration(minutes: 1))) &&
            now.isBefore(taskEndTime.add(const Duration(minutes: 1)));
  }

  bool _isTaskStarting(Task task, DateTime now) {
    final taskStartTime = DateTime(now.year, now.month, now.day,
        task.timeStart.hour, task.timeStart.minute);
    return now.isAfter(taskStartTime.subtract(const Duration(minutes: 1))) &&
        now.isBefore(taskStartTime.add(const Duration(minutes: 1)));
  }

  bool _isTaskEnding(Task task, DateTime now) {
    final taskEndTime = DateTime(
        now.year, now.month, now.day, task.timeEnd.hour, task.timeEnd.minute);
    return now.isAfter(taskEndTime.subtract(const Duration(minutes: 1))) &&
        now.isBefore(taskEndTime.add(const Duration(minutes: 1)));
  }

  void _sendTaskReminder(Task task) {
    final reminderProvider =
        Provider.of<ReminderProvider>(context, listen: false);
    final currentDate = DateTime.now();
    final formattedDate =
        DateFormat.yMd(context.locale.toString()).format(currentDate);
    if (reminderProvider.autoReminderEnabled) {
      if (task.completed) {
        final message =
            '${'task'.tr()}: ${task.title} ($formattedDate) ${'completed'.tr()}';
        reminderProvider.showReminderNotification(message, task.id!);
      } else {
        final message =
            '${'task'.tr()}: ${task.title} ($formattedDate) ${'not_completed'.tr()}';
        reminderProvider.showReminderNotification(message, task.id!);
      }
    }
  }

  Future<void> _deleteTask(Task task) async {
    await DBHelper.instance.deleteTask(task.id!);
    _reloadTasks();
  }

  Future<void> _toggleCompletion(Task task) async {
    final updatedTask = task.copyWith(completed: !task.completed);
    await DBHelper.instance.updateTask(updatedTask);
    _sendTaskReminder(updatedTask);
    _reloadTasks();
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  void _filterTasks() {
    setState(() {
      filteredTasks = tasks.where((task) {
        final isOnSelectedDay =
            _selectedDay != null ? _isTaskOnDate(task, _selectedDay!) : false;
        final containsKeyword = task.title
                .toLowerCase()
                .contains(_searchController.text.toLowerCase()) ||
            task.description
                .toLowerCase()
                .contains(_searchController.text.toLowerCase());
        return isOnSelectedDay && containsKeyword;
      }).toList();
    });
  }

  bool _isTaskOnDate(Task task, DateTime date) {
    final normalizedDate = _normalizeDate(date);
    final normalizedStartDate = _normalizeDate(task.dateStart);
    final normalizedEndDate = _normalizeDate(task.dateEnd);
    if (!task.periodic) {
      return !normalizedDate.isBefore(normalizedStartDate) &&
          !normalizedDate.isAfter(normalizedEndDate);
    }
    if (!normalizedDate.isBefore(normalizedStartDate) &&
        !normalizedDate.isAfter(normalizedEndDate)) {
      return true;
    }
    if (normalizedDate.isBefore(normalizedStartDate)) {
      return false;
    }
    final taskDuration =
        normalizedEndDate.difference(normalizedStartDate).inDays + 1;
    final cycleLength = taskDuration + task.dayOff;
    final dayDifference = normalizedDate.difference(normalizedStartDate).inDays;
    final positionInCycle = dayDifference % cycleLength;
    return positionInCycle < taskDuration;
  }

  List<Task> _getTasksForSelectedDay() {
    return tasks.where((task) {
      if (_selectedDay == null) return false;
      final containsKeyword = task.title
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()) ||
          task.description
              .toLowerCase()
              .contains(_searchController.text.toLowerCase());
      return _isTaskOnDate(task, _selectedDay!) && containsKeyword;
    }).toList();
  }

  void _openAddEditTaskScreen({Task? task}) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => AddEditTaskScreen(task: task),
    ));
    _reloadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final displayProvider = Provider.of<DisplaySettingsProvider>(context);
    final weekStart = displayProvider.weekStartMonday
        ? StartingDayOfWeek.monday
        : StartingDayOfWeek.sunday;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    if (isLandscape && _calendarFormat == CalendarFormat.month) {
      _calendarFormat = CalendarFormat.week;
    } else if (!isLandscape && _calendarFormat == CalendarFormat.week) {
      _calendarFormat = CalendarFormat.month;
    }

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primaryBlue),
              child: Text('menu'.tr(),
                  style: const TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              title: Text('home'.tr()),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              title: Text('settings'.tr()),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsScreen()));
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: Text('app_title'.tr()),
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openAddEditTaskScreen(),
          ),
        ],
      ),
      body: isLandscape
          ? SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'search_tasks'.tr(),
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: AppColors.primaryBlue, width: 2),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ListView(
                            children: [
                              TableCalendar(
                                locale: context.locale.toString(),
                                availableCalendarFormats: const {
                                  CalendarFormat.week: '',
                                },
                                calendarFormat: _calendarFormat,
                                onFormatChanged: null,
                                rowHeight: 45,
                                daysOfWeekHeight: 20,
                                startingDayOfWeek: weekStart,
                                focusedDay: _focusedDay,
                                firstDay: DateTime.utc(2020, 1, 1),
                                lastDay: DateTime.utc(2030, 12, 31),
                                selectedDayPredicate: (day) =>
                                    isSameDay(_selectedDay, day),
                                onDaySelected: (selectedDay, focusedDay) {
                                  setState(() {
                                    _selectedDay = selectedDay;
                                    _focusedDay = focusedDay;
                                  });
                                  _filterTasks();
                                },
                                calendarBuilders: CalendarBuilders(
                                  markerBuilder: (context, date, events) {
                                    final normalizedDate = DateTime(
                                        date.year, date.month, date.day);
                                    final tasksForDate = tasks
                                        .where((task) =>
                                            _isTaskOnDate(task, normalizedDate))
                                        .toList();
                                    if (tasksForDate.isNotEmpty) {
                                      return TaskMarkers(tasks: tasksForDate);
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  '${'selected_date'.tr()}: ${DateFormat.yMMMMd(context.locale.toString()).format(_selectedDay ?? DateTime.now())}',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _getTasksForSelectedDay().length,
                            itemBuilder: (context, index) {
                              final task = _getTasksForSelectedDay()[index];
                              return GestureDetector(
                                onTap: () => _openAddEditTaskScreen(task: task),
                                onLongPress: () async {
                                  bool? confirmDelete = await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('confirm_delete'.tr()),
                                        content:
                                            Text('delete_confirmation'.tr()),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context)
                                                    .pop(false),
                                            child: Text('cancel'.tr()),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            child: Text('delete'.tr()),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  if (confirmDelete == true) {
                                    await _deleteTask(task);
                                  }
                                },
                                child: Card(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  color: task.color,
                                  child: ListTile(
                                    leading: Checkbox(
                                      value: task.completed,
                                      onChanged: (value) async {
                                        if (task.id != null) {
                                          await _toggleCompletion(task);
                                        }
                                      },
                                    ),
                                    title: Text(task.title,
                                        style: const TextStyle(
                                            color: Colors.white)),
                                    subtitle: Text(
                                        task.timeStart.format(context),
                                        style: const TextStyle(
                                            color: Colors.white70)),
                                    trailing: Text(task.assignee,
                                        style: const TextStyle(
                                            color: Colors.white)),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'search_tasks'.tr(),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: AppColors.primaryBlue, width: 2),
                      ),
                    ),
                  ),
                ),
                TableCalendar(
                  locale: context.locale.toString(),
                  availableCalendarFormats: const {
                    CalendarFormat.month: '',
                  },
                  calendarFormat: _calendarFormat,
                  onFormatChanged: null,
                  startingDayOfWeek: weekStart,
                  focusedDay: _focusedDay,
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    _filterTasks();
                  },
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, date, events) {
                      final normalizedDate =
                          DateTime(date.year, date.month, date.day);
                      final tasksForDate = tasks
                          .where((task) => _isTaskOnDate(task, normalizedDate))
                          .toList();
                      if (tasksForDate.isNotEmpty) {
                        return TaskMarkers(tasks: tasksForDate);
                      }
                      return null;
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    '${'selected_date'.tr()}: ${DateFormat.yMMMMd(context.locale.toString()).format(_selectedDay ?? DateTime.now())}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _getTasksForSelectedDay().length,
                    itemBuilder: (context, index) {
                      final task = _getTasksForSelectedDay()[index];
                      return GestureDetector(
                        onTap: () => _openAddEditTaskScreen(task: task),
                        onLongPress: () async {
                          bool? confirmDelete = await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text('confirm_delete'.tr()),
                                content: Text('delete_confirmation'.tr()),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: Text('cancel'.tr()),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: Text('delete'.tr()),
                                  ),
                                ],
                              );
                            },
                          );
                          if (confirmDelete == true) {
                            await _deleteTask(task);
                          }
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          color: task.color,
                          child: ListTile(
                            leading: Checkbox(
                              value: task.completed,
                              onChanged: (value) async {
                                if (task.id != null) {
                                  await _toggleCompletion(task);
                                }
                              },
                            ),
                            title: Text(task.title,
                                style: const TextStyle(color: Colors.white)),
                            subtitle: Text(task.timeStart.format(context),
                                style: const TextStyle(color: Colors.white70)),
                            trailing: Text(task.assignee,
                                style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
