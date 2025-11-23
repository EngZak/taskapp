class Project {
  String? projectId;
  String? title;
  String? description;
  List<String>? users;
  DateTime? startAt;
  DateTime? endAt;
  String? status;
  double? progress;

  Project({
    this.projectId,
    this.title,
    this.description,
    this.users,
    this.startAt,
    this.endAt,
    this.status,
    this.progress,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      projectId: json['project_id'],
      title: json['title'],
      description: json['description'],
      users: (json['users'] as List?)?.map((e) => e.toString()).toList(),
      startAt: json['startAt'] != null ? DateTime.tryParse(json['startAt']) : null,
      endAt: json['endAt'] != null ? DateTime.tryParse(json['endAt']) : null,
      status: json['status'],
      progress: json['progress'] != null ? (json['progress'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'project_id': projectId,
      'title': title,
      'description': description,
      'users': users,
      'startAt': startAt?.toIso8601String(),
      'endAt': endAt?.toIso8601String(),
      'status': status,
      'progress': progress,
    };
  }
}
