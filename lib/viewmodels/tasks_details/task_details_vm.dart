import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskapp/viewmodels/tasks_details/task_details_state.dart';

import '../../models/task.dart';

class TaskDetailsVm extends Cubit<TaskDetailsState> {
  String projectId;
  String taskId;

  TaskDetailsVm({
    required this.projectId,
    required this.taskId,
  }) : super(TaskDetailsState.initial()) {
    loadTask();
  }

  FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> loadTask() async {
    emit(state.copyWith(loading: true));

    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await _firestore
          .collection("projects")
          .doc(projectId)
          .collection("tasks")
          .doc(taskId)
          .get();

      if (!doc.exists) {
        emit(state.copyWith(
          loading: false,
          error: "Task not found",
        ));
        return;
      }

      Map<String, dynamic> json = doc.data()!;
      json["task_id"] = doc.id;      // ensure ID is set
      json["project_id"] = projectId;

      TaskModel task = TaskModel.fromJSON(json);

      emit(state.copyWith(task: task, loading: false));
    } catch (e) {
      emit(state.copyWith(
        loading: false,
        error: e.toString(),
      ));
    }
  }
}
