import '../../models/task.dart';

class TaskDetailsState {
  TaskModel? task;
  bool loading;
  String? error;

  TaskDetailsState({
    required this.task,
    required this.loading,
    required this.error,
  });

  factory TaskDetailsState.initial() =>
      TaskDetailsState(task: null, loading: true, error: null);

  TaskDetailsState copyWith({
    TaskModel? task,
    bool? loading,
    String? error,
  }) {
    return TaskDetailsState(
      task: task ?? this.task,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}
