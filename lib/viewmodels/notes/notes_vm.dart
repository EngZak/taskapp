import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskapp/viewmodels/notes/notes_states.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../models/note.dart';

class NotesVm extends Cubit<NotesState>{
  NotesVm():super(EmptyNotes());
   FirebaseFirestore _db=FirebaseFirestore.instance;
   FirebaseStorage _storage = FirebaseStorage.instance;

  Future<bool>addNewNote(Note n,{File?image})async{
    try{
      String? img;
      if(image != null) {
        img = await addFile(image);
      }
      n.image = img ?? "";
      n.id ??= _db.collection("notes").doc().id;
      await _db.collection("notes").doc(n.id).set({
        ...n.toJSON(),
        "createdAt": FieldValue.serverTimestamp(),
      });
      return true;
    }
    catch (e) {
      return false;
    }

  }
  loadNewNote(){
    emit(LoadingNotes());
    _db.collection("notes").snapshots();
  }
  Stream<QuerySnapshot<Map<String, dynamic>>> loadAllNotes() {
    emit(LoadingNotes());
    return _db.collection("notes").orderBy("createdAt", descending: true).snapshots();
  }

  Future<String?> addFile(File f)async{
    int randNo = Random().nextInt(1000000);
    Reference ref = _storage.ref("images/notes/$randNo.png");
    String? imgURL;
    UploadTask task = ref.putFile(f);
    await task.whenComplete(()async{
      imgURL = await ref.getDownloadURL();
    });
    return imgURL;

  }
}