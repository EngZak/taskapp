import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:taskapp/models/project.dart';
import 'package:taskapp/views/screens/task_details_screen.dart';
import '../../models/app_user.dart';
import '../../models/task.dart';
import '../../viewmodels/projects_details/project_details_state.dart';
import '../../viewmodels/projects_details/project_details_vm.dart';
import '../components/task_card.dart';
import 'add_edit_task_screen.dart';

class ProjectDetailsScreen extends StatelessWidget {
  String projectId;

  ProjectDetailsScreen({super.key, required this.projectId});


  static Route route(Object? args) {
    String projectId = args as String;
    return MaterialPageRoute(
      builder: (_) => ProjectDetailsScreen(projectId: projectId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectDetailsVm(projectId),
      child: const _ProjectDetailsView(),
    );
  }
}

class _ProjectDetailsView extends StatefulWidget {
  const _ProjectDetailsView({Key? key}) : super(key: key);

  @override
  State<_ProjectDetailsView> createState() => _ProjectDetailsViewState();
}

class _ProjectDetailsViewState extends State<_ProjectDetailsView> {
  DateFormat dateFormat = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    ProjectDetailsVm projectDetailsVm = context.read<ProjectDetailsVm>();

    return Scaffold(
      appBar: AppBar(title: Text('Project Details')),
      floatingActionButton: FloatingActionButton.extended(
        icon:  Icon(Icons.add),
        label:  Text('New Task'),
        onPressed: () async {

          List<AppUser> projectUsers = projectDetailsVm.projectUsers;

          dynamic result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditTaskScreen(
                projectId: projectDetailsVm.state.project!.projectId!,
                projectUsers: projectUsers,
              ),
            ),
          );


          if (result == true) {
            projectDetailsVm.refreshProject();
          }
        },
      ),
      body: SafeArea(
        child: BlocBuilder<ProjectDetailsVm, ProjectDetailsState>(
          builder: (context, state) {
            if (state.loading && state.project == null) {
              return Center(child: CircularProgressIndicator());
            }

            if (state.error != null) {
              return Center(child: Text("Error: ${state.error}"));
            }

            Project project = state.project!;
            List<TaskModel> tasks = projectDetailsVm.filteredTasks();

            return RefreshIndicator(
              onRefresh: () async {
                projectDetailsVm.refreshProject();
              },
              child: SingleChildScrollView(
                physics:  AlwaysScrollableScrollPhysics(),
                padding:  EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title ?? "No Project",
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                     SizedBox(height: 6),
                    Text(
                      project.description ?? "",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                     SizedBox(height: 18),


                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                             Icon(Icons.calendar_today_outlined, size: 18),
                             SizedBox(width: 6),
                            Text("Start: ${project.startAt != null ? dateFormat.format(project.startAt!) : '-'}"),
                          ],
                        ),
                        Row(
                          children: [
                             Icon(Icons.flag_outlined, size: 18, color: Colors.red),
                             SizedBox(width: 6),
                            Text("Due: ${project.endAt != null ? dateFormat.format(project.endAt!) : '-'}"),
                          ],
                        ),
                      ],
                    ),
                     SizedBox(height: 24),

                    // Team members
                    Text("Team Members", style: Theme.of(context).textTheme.titleMedium),
                     SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: [
                        for (var id in project.users ?? [])
                          CircleAvatar(
                            child: Text(
                              id.length > 2 ? id.substring(0, 2).toUpperCase() : id.toUpperCase(),
                              style:  TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    // SizedBox(height: 24),

                    // // Filters
                    // Text("Filters", style: Theme.of(context).textTheme.titleMedium),
                    //  SizedBox(height: 10),
                    //
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: DropdownButtonFormField<String>(
                    //         value: state.statusFilter,
                    //         decoration:  InputDecoration(labelText: 'Status'),
                    //         items:  [
                    //           DropdownMenuItem(value: 'All', child: Text('All')),
                    //           DropdownMenuItem(value: 'Todo', child: Text('Todo')),
                    //           DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                    //           DropdownMenuItem(value: 'Done', child: Text('Done')),
                    //         ],
                    //         onChanged: (v) => projectDetailsVm.setStatusFilter(v ?? 'All'),
                    //       ),
                    //     ),
                    //     const SizedBox(width: 10),
                    //     Expanded(
                    //       child: DropdownButtonFormField<String>(
                    //         value: state.assigneeFilter,
                    //         decoration: const InputDecoration(labelText: 'Assignee'),
                    //         items: [
                    //           const DropdownMenuItem(value: 'All', child: Text('All')),
                    //           const DropdownMenuItem(value: 'Unassigned', child: Text('Unassigned')),
                    //           ...(project.users ?? []).map((id) =>
                    //               DropdownMenuItem(
                    //                   value: id,
                    //                   child: Text(
                    //                     id.length > 10 ? '${id.substring(0, 8)}...' : id,
                    //                     style: const TextStyle(fontSize: 10),
                    //                   )
                    //               )
                    //           ),
                    //         ],
                    //         onChanged: (v) => projectDetailsVm.setAssigneeFilter(v ?? 'All'),
                    //       ),
                    //     ),
                     // ],
                   // ),

                     SizedBox(height: 24),

                    // Tasks section
                    Text("Tasks", style: Theme.of(context).textTheme.titleMedium),
                     SizedBox(height: 10),

                    if (tasks.isEmpty)
                      const Text("No tasks found.")
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tasks.length,
                        itemBuilder: (context, i) {
                          TaskModel t = tasks[i];
                          return TaskCard(
                            title: t.title ?? "",
                            description: t.description ?? "",
                            status: t.status ?? "Todo",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TaskDetailsScreen(
                                    projectId: project.projectId!,
                                    taskId: t.taskId!,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),

                    const SizedBox(height: 50),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}