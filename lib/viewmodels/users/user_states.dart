import 'package:firebase_auth/firebase_auth.dart';

import '../../models/app_user.dart';

abstract class UserStates{}

class EmptyUsers extends UserStates{}
class LoadingUsers extends UserStates{}
class LoadedUsers extends UserStates{

  List<AppUser> users;
  LoadedUsers({required this.users});

}
class ErrorUsers extends UserStates{}
