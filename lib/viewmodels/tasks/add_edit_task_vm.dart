import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../helpers/fcm_helper.dart';
import '../../helpers/local_notification_helper.dart';

import '../../models/task.dart';
import 'add_edit_task_state.dart';

class AddEditTaskVm extends Cubit<AddEditTaskState> {
  String projectId;
  FirebaseFirestore _db = FirebaseFirestore.instance;
  FCMHelper fcmHelper = FCMHelper();
  LocalNotificationHelper localNotificationHelper = LocalNotificationHelper();

  TaskModel? existingTask;

  AddEditTaskVm({
    required this.projectId,
    this.existingTask,
  }) : super(AddEditTaskState.initial());

  Future<void> saveTask({
    required String title,
    required String description,
    required String status,
    List<String>? assignees,
    DateTime? startDate,
    DateTime? deadline,
  }) async {
    emit(state.copyWith(saving: true));

    try {
      DocumentReference? createdDocRef;
      String? finalTaskId;

      if (existingTask == null) {

        TaskModel newTask = TaskModel(
          projectId: projectId,
          title: title,
          description: description,
          status: status,
          assignees: assignees ?? [],
          startDate: startDate,
          deadline: deadline,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        createdDocRef = await _db
            .collection("projects")
            .doc(projectId)
            .collection("tasks")
            .add(newTask.toJson());

        await createdDocRef.update({"task_id": createdDocRef.id});

        finalTaskId = createdDocRef.id;


        await localNotificationHelper.showSimple(
          "Task Created",
          "Task '$title' has been created successfully",
        );
      } else {

        existingTask!
          ..title = title
          ..description = description
          ..status = status
          ..assignees = assignees
          ..startDate = startDate
          ..deadline = deadline
          ..updatedAt = DateTime.now();

        await _db
            .collection("projects")
            .doc(projectId)
            .collection("tasks")
            .doc(existingTask!.taskId)
            .update(existingTask!.toJson());

        finalTaskId = existingTask!.taskId;


        await localNotificationHelper.showSimple(
          "Task Updated",
          "Task '$title' has been updated",
        );
      }

      if (assignees != null && assignees.isNotEmpty && finalTaskId != null) {
        await _sendTaskNotifications(
          title: title,
          description: description,
          assignees: assignees,
          taskId: finalTaskId,
          isNewTask: existingTask == null,
        );
      }

      emit(state.copyWith(saving: false, success: true));
    } catch (e) {
      emit(state.copyWith(saving: false, error: e.toString()));
    }
  }


  Future<void> _sendTaskNotifications({
    required String title,
    required String description,
    required List<String> assignees,
    required String taskId,
    required bool isNewTask,
  }) async {
    try {
      for (final userId in assignees) {
        // Get user's FCM token
        final tokenDoc = await _db.collection("users").doc(userId).get();
        final token = tokenDoc.data()?['fcm_token'];

        if (token != null) {
          // Create notification data
          final notificationData = {
            "to": token,
            "notification": {
              "title": isNewTask ? "New Task Assigned" : "Task Updated",
              "body": isNewTask
                  ? "Task '$title' has been assigned to you"
                  : "Task '$title' has been updated",
              "sound": "default",
            },
            "data": {
              "project_id": projectId,
              "task_id": taskId,
              "click_action": "FLUTTER_NOTIFICATION_CLICK",
            },
            "priority": "high",
          };


          print("Sending FCM notification to user $userId: ${notificationData.toString()}");


          await localNotificationHelper.showSimple(
            notificationData["notification"]["title"],
            notificationData["notification"]["body"],
          );
        }
      }
    } catch (e) {
      print("Error sending notifications: $e");
    }
  }
}