import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskapp/models/task.dart';
import 'package:taskapp/viewmodels/tasks_details/task_details_vm.dart';

import '../../viewmodels/tasks_details/task_details_state.dart';

class TaskDetailsScreen extends StatelessWidget {
  final String projectId;
  final String taskId;

  const TaskDetailsScreen({
    super.key,
    required this.projectId,
    required this.taskId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskDetailsVm(
        projectId: projectId,
        taskId: taskId,
      ),
      child:  _TaskDetailsView(),
    );
  }
}

class _TaskDetailsView extends StatelessWidget {
  const _TaskDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title:  Text("Task Details")),
      body: BlocBuilder<TaskDetailsVm, TaskDetailsState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null) {
            return Center(child: Text(state.error!));
          }

          TaskModel task = state.task!;

          return Padding(
            padding:  EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title!,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall!
                        .copyWith(fontWeight: FontWeight.bold)),
                 SizedBox(height: 10),

                Text(task.description!,
                    style:  TextStyle(fontSize: 16)),
                 SizedBox(height: 20),

                Row(
                  children: [
                     Icon(Icons.flag_circle_outlined),
                     SizedBox(width: 8),
                    Text("Status: ${task.status}"),
                  ],
                ),
                 SizedBox(height: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children:  [
                        Icon(Icons.person_outline),
                        SizedBox(width: 8),
                        Text('Assigned to:'),
                      ],
                    ),
                     SizedBox(height: 8),
                    if (task.assignees == null || task.assignees!.isEmpty)
                      const Text('Unassigned')
                    else
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: task.assignees!.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) => Chip(label: Text(task.assignees![i])),
                        ),
                      ),
                  ],
                ),


                 SizedBox(height: 10),

                if (task.startDate != null)
                  Row(
                    children: [
                      Icon(Icons.calendar_today),
                      SizedBox(width: 8),
                      Text("Start: ${task.startDate}"),
                    ],
                  ),

                if (task.deadline != null)
                  Row(
                    children: [
                      Icon(Icons.timer_outlined),
                      SizedBox(width: 8),
                      Text("Deadline: ${task.deadline}"),
                    ],
                  ),

                Spacer(),

                ElevatedButton(
                  onPressed: () {

                  },
                  child:  Text("Edit Task"),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
