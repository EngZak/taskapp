import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'project_details_state.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../models/app_user.dart';

class ProjectDetailsVm extends Cubit<ProjectDetailsState> {
  final String projectId;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription? _projectSub;
  StreamSubscription? _tasksSub;
  List<AppUser> _projectUsers = [];
  bool _usersLoaded = false;

  ProjectDetailsVm(this.projectId) : super(ProjectDetailsState(loading: true)) {
    _init();
  }

  void _init() {
    emit(state.copyWith(loading: true));


    _projectSub = _db
        .collection("projects")
        .doc(projectId)
        .snapshots()
        .listen((doc) async {
      if (doc.exists) {
        Map<String, dynamic> json = doc.data()!;
        json["project_id"] = doc.id;
        Project project = Project.fromJson(json);
        emit(state.copyWith(project: project));

        // Load project users when project is loaded
        await loadProjectUsers();
      }
    }, onError: (e) {
      emit(state.copyWith(error: e.toString()));
    });

    _tasksSub = _db.collection('projects').doc(projectId).collection('tasks')
        .where("project_id", isEqualTo: projectId)
        .snapshots()
        .listen((snap) {

      List<TaskModel> list = snap.docs.map((d) {
        Map<String, dynamic> json = d.data();
        json["taskId"] = d.id;
        return TaskModel.fromJSON(json);
      }).toList();

      emit(state.copyWith(tasks: list));
    });

  }

  Future<void> loadProjectUsers() async {
    if (state.project?.users == null || state.project!.users!.isEmpty) {
      _projectUsers = [];
      _usersLoaded = true;
      return;
    }

    try {
      List<String> userIds = state.project!.users!;

      List<AppUser> loadedUsers = [];

      for (int i = 0; i < userIds.length; i += 10) {
        List<String> batch = userIds.skip(i).take(10).toList();

        QuerySnapshot<Map<String,dynamic>> usersSnapshot = await _db
            .collection("users")
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        List<AppUser> batchUsers = usersSnapshot.docs.map((doc) {
          Map<String, dynamic> data = doc.data();
          data['id'] = doc.id;
          return AppUser.fromJSON(data);
        }).toList();

        loadedUsers.addAll(batchUsers);
      }

      _projectUsers = loadedUsers;
      _usersLoaded = true;


    } catch (e) {
      print("Error loading project users: $e");
      _projectUsers = [];
      _usersLoaded = true;
    }
  }

  List<AppUser> get projectUsers {
    if (!_usersLoaded) {
      loadProjectUsers();
      return [];
    }
    return _projectUsers;
  }

  bool get areUsersLoaded => _usersLoaded;

  // Refresh project data
  void refreshProject() {
    _init();
  }


  void setStatusFilter(String value) {
    emit(state.copyWith(statusFilter: value));
  }

  void setAssigneeFilter(String value) {
    emit(state.copyWith(assigneeFilter: value));
  }

  List<TaskModel> filteredTasks() {
    return state.tasks.where((t) {
      bool matchStatus =
          state.statusFilter == 'All' || t.status == state.statusFilter;

      bool matchAssignee;
      List<String>? assignees = t.assignees;

      if (state.assigneeFilter == 'All') {
        matchAssignee = true;
      } else if (state.assigneeFilter == 'Unassigned') {
        matchAssignee = assignees == null || assignees.isEmpty;
      } else {
        matchAssignee = assignees != null && assignees.contains(state.assigneeFilter);
      }

      return matchStatus && matchAssignee;
    }).toList();
  }

  @override
  Future<void> close() {
    _projectSub?.cancel();
    _tasksSub?.cancel();
    return super.close();
  }
}