import 'package:taskapp/models/project.dart';
import 'package:taskapp/models/task.dart';

class ProjectDetailsState {
   bool loading;
   Project? project;
   List<TaskModel> tasks;
   List<String> projectUserIds;

   String statusFilter;
   String assigneeFilter;
   String? error;

  ProjectDetailsState({
    this.loading = false,
    this.project,
    this.tasks = const [],
    this.projectUserIds = const [],
    this.statusFilter = 'All',
    this.assigneeFilter = 'All',
    this.error,
  });

  ProjectDetailsState copyWith({
    bool? loading,
    Project? project,
    List<TaskModel>? tasks,
    List<String>? projectUserIds,
    String? statusFilter,
    String? assigneeFilter,
    String? error,
  }) {
    return ProjectDetailsState(
      loading: loading ?? this.loading,
      project: project ?? this.project,
      tasks: tasks ?? this.tasks,
      projectUserIds: projectUserIds ?? this.projectUserIds,
      statusFilter: statusFilter ?? this.statusFilter,
      assigneeFilter: assigneeFilter ?? this.assigneeFilter,
      error: error,
    );
  }
}