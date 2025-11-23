import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskapp/models/project.dart';
import 'project_states.dart';

class ProjectsVm extends Cubit<ProjectStates> {
  ProjectsVm() : super(EmptyProjects());

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> loadProjectsOnce() async {
    emit(LoadingProjects());
    try {
      QuerySnapshot<Map<String, dynamic>> snap = await _db.collection("projects").get();

      List<Project> list = snap.docs.map((doc) {
        Map<String, dynamic> json = doc.data();
        json["project_id"] = doc.id;
        return Project.fromJson(json);
      }).toList();

      emit(LoadedProjects(projects: list));
    } catch (e) {
      emit(ErrorProjects(e.toString()));
    }
  }


  Stream<List<Project>> projectStream() {
    return _db.collection("projects").snapshots().map((snap) {
      return snap.docs.map((doc) {
        Map<String, dynamic> json = doc.data();
        json["project_id"] = doc.id;
        return Project.fromJson(json);
      }).toList();
    });
  }


  void listenToProjects() {
    emit(LoadingProjects());

    projectStream().listen(
          (projects) => emit(LoadedProjects(projects: projects)),
      onError: (e) => emit(ErrorProjects(e.toString())),
    );
  }

  Future<bool> createProject(Project project) async {
    try {
      DocumentReference<Map<String, dynamic>> docRef = await _db.collection("projects").add(project.toJson());
      await docRef.update({"project_id": docRef.id});
      return true;
    } catch (e) {
      return false;
    }
  }
}
