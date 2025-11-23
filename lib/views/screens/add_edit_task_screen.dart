import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../models/app_user.dart';
import '../../viewmodels/tasks/add_edit_task_vm.dart';
import '../../viewmodels/tasks/add_edit_task_state.dart';
import '../components/custom_button.dart';
import '../components/custom_textfield.dart';
import '../components/users_list.dart';

class AddEditTaskScreen extends StatefulWidget {
  final String projectId;
  final TaskModel? task;
  final List<AppUser> projectUsers;

  const AddEditTaskScreen({
    super.key,
    required this.projectId,
    this.task,
    required this.projectUsers, // Required parameter
  });

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  DateTime? startDate;
  DateTime? deadline;
  String status = 'Todo';
  List<AppUser> selectedUsers = [];

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      titleController.text = widget.task!.title!;
      descriptionController.text = widget.task!.description!;
      status = widget.task!.status!;
      startDate = widget.task!.startDate;
      deadline = widget.task!.deadline;


      if (widget.task!.assignees != null) {
        selectedUsers = widget.projectUsers.where((user) =>
            widget.task!.assignees!.contains(user.id)
        ).toList();
      }
    }
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    DateTime now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        if (isStart) startDate = picked;
        else deadline = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    DateFormat dateFormat = DateFormat('dd MMM yyyy');

    return BlocProvider(
      create: (_) => AddEditTaskVm(
        projectId: widget.projectId,
        existingTask: widget.task,
      ),
      child: BlocListener<AddEditTaskVm, AddEditTaskState>(
        listenWhen: (prev, next) =>
        prev.saving != next.saving ||
            prev.success != next.success ||
            prev.error != next.error,
        listener: (context, state) {
          if (state.success) {
            Navigator.of(context).pop(true);
          } else if (state.error != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(widget.task == null ? 'Add Task' : 'Edit Task')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(controller: titleController, label: 'Task Title'),
                   SizedBox(height: 12),
                  CustomTextField(
                    controller: descriptionController,
                    label: 'Description',
                    //maxLines: 3,
                  ),
                   SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(context, true),
                          icon:  Icon(Icons.calendar_today_outlined),
                          label: Text(startDate == null
                              ? 'Start Date'
                              : dateFormat.format(startDate!)),
                        ),
                      ),
                       SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(context, false),
                          icon:  Icon(Icons.flag_outlined),
                          label: Text(deadline == null
                              ? 'Deadline'
                              : dateFormat.format(deadline!)),
                        ),
                      ),
                    ],
                  ),
                   SizedBox(height: 12),
                  // DropdownButtonFormField<String>(
                  //   value: status,
                  //   decoration:  InputDecoration(
                  //     labelText: 'Status',
                  //     border: OutlineInputBorder(),
                  //   ),
                  //   items:  [
                  //     DropdownMenuItem(value: 'Todo', child: Text('Todo')),
                  //     DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                  //     DropdownMenuItem(value: 'Done', child: Text('Done')),
                  //   ],
                  //   onChanged: (v) => setState(() => status = v ?? 'Todo'),
                  // ),
                  // const SizedBox(height: 12),


                  Text(
                    'Assign to Team Members',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),

                  if (widget.projectUsers.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text("No users assigned to this project"),
                      ),
                    )
                  else
                    UsersList(
                      users: widget.projectUsers,
                      selectedUsers: selectedUsers,
                      onChanged: (sel) => setState(() {
                        selectedUsers = sel;
                      }),
                    ),

                   SizedBox(height: 20),
                  BlocBuilder<AddEditTaskVm, AddEditTaskState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: state.saving ? 'Saving...' : 'Save Task',
                        onPressed: state.saving
                            ? null
                            : () {
                          String title = titleController.text.trim();
                          if (title.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Please enter title')));
                            return;
                          }
                          context.read<AddEditTaskVm>().saveTask(
                            title: title,
                            description: descriptionController.text.trim(),
                            status: status,
                            assignees: selectedUsers.map((u) => u.id!).toList(),
                            startDate: startDate,
                            deadline: deadline,
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}