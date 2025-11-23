import '../../models/project.dart';

abstract class ProjectStates {}

class EmptyProjects extends ProjectStates {}
class LoadingProjects extends ProjectStates {}
class LoadedProjects extends ProjectStates {
  List<Project> projects;
  LoadedProjects({required this.projects});
}
class ErrorProjects extends ProjectStates {
  final String message;
  ErrorProjects(this.message);
}
