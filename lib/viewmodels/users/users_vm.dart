import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:taskapp/viewmodels/users/user_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/app_user.dart';

class UsersVm extends Cubit<UserStates>{

  UsersVm():super(EmptyUsers());

  List<AppUser> users=[];
  FirebaseFirestore _db=FirebaseFirestore.instance;


  Future<List<AppUser>> loadUsersFromFirebase()async{
    emit(LoadingUsers());

    try {
      QuerySnapshot<Map<String,dynamic>> firebaseUsers = await _db.collection("users").get();
      List<QueryDocumentSnapshot<Map<String,dynamic>>> userDocuments=firebaseUsers.docs;
      users = userDocuments.map((item){
        Map<String, dynamic> data = item.data();
        data['id'] = item.id;
        return AppUser.fromJSON(data);
      }).toList();
      emit(LoadedUsers(users: users));
      return users;
    } catch (e) {
      emit(ErrorUsers());
      return [];
    }
  }

  // Load specific users by their IDs
  Future<List<AppUser>> loadUsersByIds(List<String> userIds) async {
    emit(LoadingUsers());

    if (userIds.isEmpty) {
      users = [];
      emit(LoadedUsers(users: []));
      return [];
    }

    try {

      List<AppUser> loadedUsers = [];

      for (int i = 0; i < userIds.length; i += 10) {
        List<String> batch = userIds.skip(i).take(10).toList();

        QuerySnapshot<Map<String,dynamic>> firebaseUsers = await _db
            .collection("users")
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        List<QueryDocumentSnapshot<Map<String,dynamic>>> userDocuments=firebaseUsers.docs;
        List<AppUser> batchUsers = userDocuments.map((item){
          Map<String, dynamic> data = item.data();
          data['id'] = item.id;
          return AppUser.fromJSON(data);
        }).toList();

        loadedUsers.addAll(batchUsers);
      }

      users = loadedUsers;
      emit(LoadedUsers(users: users));
      return users;
    } catch (e) {
      print("Error loading users by IDs: $e");
      emit(ErrorUsers());
      return [];
    }
  }


  AppUser? getUserById(String userId) {
    return users.firstWhere((user) => user.id == userId);
  }


  void clearUsers() {
    users = [];
    emit(EmptyUsers());
  }
}