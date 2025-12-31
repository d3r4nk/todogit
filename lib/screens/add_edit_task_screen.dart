import 'package:flutter/material.dart';
import 'package:to_do_app/model/db_helper.dart';
import '../model/task.dart';
import '../constants/colors.dart';
import 'package:intl/intl.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:easy_localization/easy_localization.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _assigneeController;
  late TextEditingController _dayOffController;

  Color _selectedColor = AppColors.primary;
  DateTime _dateStart = DateTime.now();
  DateTime _dateEnd = DateTime.now();
  TimeOfDay _timeStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _timeEnd = const TimeOfDay(hour: 17, minute: 0);

  bool _periodic = false;
  int? _dayOff;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _assigneeController = TextEditingController(text: t?.assignee ?? '');
    _dayOffController = TextEditingController(
      text: t?.dayOff != null ? t!.dayOff.toString() : '',
    );

    if (t != null) {
      _selectedColor = t.color;
      _dateStart = t.dateStart;
      _dateEnd = t.dateEnd;
      _timeStart = t.timeStart;
      _timeEnd = t.timeEnd;
      _periodic = t.periodic;
      _dayOff = t.dayOff;
    }
  }

  void _selectColor() async {
    Color pickedColor = _selectedColor;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('pick_color'.tr()),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _selectedColor,
            onColorChanged: (color) {
              setState(() {
                pickedColor = color;
              });
            },
            labelTypes: const [],
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              setState(() {
                _selectedColor = pickedColor;
              });
              Navigator.of(context).pop();
            },
            child: Text('select'.tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _dateStart : _dateEnd,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _dateStart = picked;
        } else {
          _dateEnd = picked;
        }
      });
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _timeStart : _timeEnd,
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _timeStart = picked;
        } else {
          _timeEnd = picked;
        }
      });
    }
  }

  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      final updatedTask = widget.task != null
          ? widget.task!.copyWith(
              title: _titleController.text,
              description: _descController.text,
              color: _selectedColor,
              assignee: _assigneeController.text,
              dateStart: _dateStart,
              dateEnd: _dateEnd,
              timeStart: _timeStart,
              timeEnd: _timeEnd,
              periodic: _periodic,
              dayOff: _periodic ? (_dayOff ?? 0) : 0,
            )
          : Task(
              id: null,
              title: _titleController.text,
              description: _descController.text,
              color: _selectedColor,
              assignee: _assigneeController.text,
              dateStart: _dateStart,
              dateEnd: _dateEnd,
              timeStart: _timeStart,
              timeEnd: _timeEnd,
              periodic: _periodic,
              dayOff: _periodic ? (_dayOff ?? 0) : 0,
              completed: false,
            );

      if (widget.task == null) {
        await DBHelper.instance.insertTask(updatedTask);
      } else {
        await DBHelper.instance.updateTask(updatedTask);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'add_task'.tr() : 'edit_task'.tr()),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _saveTask)
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'title'.tr()),
                validator: (value) =>
                    value == null || value.isEmpty ? 'enter_title'.tr() : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(labelText: 'description'.tr()),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text("color".tr()),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _selectColor,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: _selectedColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black26),
                      ),
                    ),
                  )
                ],
              ),
              TextFormField(
                controller: _assigneeController,
                decoration: InputDecoration(labelText: 'assignee'.tr()),
              ),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: Text(
                          "${'start_date'.tr()}: ${DateFormat.yMMMMd(context.locale.toString()).format(_dateStart)}"),
                      onTap: () => _pickDate(true),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: Text(
                          "${'end_date'.tr()}: ${DateFormat.yMMMMd(context.locale.toString()).format(_dateEnd)}"),
                      onTap: () => _pickDate(false),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: Text("${'start_time'.tr()}: ${_timeStart.format(context)}"),
                      onTap: () => _pickTime(true),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: Text("${'end_time'.tr()}: ${_timeEnd.format(context)}"),
                      onTap: () => _pickTime(false),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                title: Text('periodic_task'.tr()),
                value: _periodic,
                onChanged: (val) {
                  setState(() => _periodic = val);
                },
              ),
              if (_periodic)
                TextFormField(
                  controller: _dayOffController,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: 'day_off_label'.tr()),
                  validator: (val) {
                    if (_periodic) {
                      if (val == null || val.isEmpty) {
                        return 'enter_day_off'.tr();
                      }
                      if (int.tryParse(val) == null) {
                        return 'day_off_number'.tr();
                      }
                    }
                    return null;
                  },
                  onChanged: (val) => _dayOff = int.tryParse(val),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
