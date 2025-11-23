import 'package:cloud_firestore/cloud_firestore.dart';
class TaskModel {
  String? taskId;
  String? projectId;
  String? title;
  String? description;
  String? status;
  List<String>? assignees;
  DateTime? startDate;
  DateTime? deadline;
  DateTime? createdAt;
  DateTime? updatedAt;

  TaskModel({
    this.taskId,
    this.projectId,
    this.title,
    this.description,
    this.status,
    this.assignees,
    this.startDate,
    this.deadline,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskModel.fromJSON(Map<String, dynamic> map) {
    return TaskModel(
      taskId: map['task_id'],
      projectId: map['project_id'],
      title: map['title'],
      description: map['description'],
      status: map['status'],
      assignees: List<String>.from(map['assignees'] ?? []),
      startDate: map['start_date'] != null ? (map['start_date'] as Timestamp).toDate() : null,
      deadline: map['deadline'] != null ? (map['deadline'] as Timestamp).toDate() : null,
      createdAt: map['created_at'] != null ? (map['created_at'] as Timestamp).toDate() : null,
      updatedAt: map['updated_at'] != null ? (map['updated_at'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toJson() => {
    "task_id": taskId,
    "project_id": projectId,
    "title": title,
    "description": description,
    "status": status,
    "assignees": assignees ?? [],
    "start_date": startDate,
    "deadline": deadline,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
