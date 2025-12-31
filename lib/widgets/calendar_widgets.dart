import 'package:flutter/material.dart';
import 'package:to_do_app/model/task.dart';

class TaskMarkers extends StatelessWidget {
  final List<Task> tasks;

  const TaskMarkers({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: tasks.take(4).map((task) {
            return Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: task.color,
                shape: BoxShape.circle,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
