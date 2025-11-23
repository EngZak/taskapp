import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:taskapp/models/app_user.dart';

class AuthVm{
 FirebaseAuth _firebaseAuth= FirebaseAuth.instance;
 FirebaseFirestore _db = FirebaseFirestore.instance;

Future<dynamic> loginByEmailAndPassword({required String email,required String password})async{
  try{
    //UserCredential firebaseUser = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    return true;

  }on FirebaseAuthException catch (e) {
    return e.message ?? e.code;
  }
  catch (e) {
    return e.toString();
  }

}


Future<dynamic>createAccountByEmailAndPassword({required AppUser user})async {
  try {

    UserCredential cred  = await _firebaseAuth
        .createUserWithEmailAndPassword(
        email: user.email!, password: user.password!);
    await cred.user!.updateDisplayName(user.name);
    user.id = cred.user!.uid;
    await _db.collection("users").doc(user.id).set(user.toJSON());//but this will add the user with the same doc id from the firebase
   // _db.collection("users").add(user.toJSON());// this will add the user with random id
    return true;
  }on FirebaseAuthException catch (e) {
    return e.message ?? e.code;
  }
  catch (e) {
    return e.toString();
  }
}
Future<dynamic> signInByGoogle()async {

  try{
    GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if(googleUser!=null)
    {
      GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      OAuthCredential credentials=GoogleAuthProvider.credential(idToken: googleAuth.idToken,accessToken: googleAuth.accessToken,);
      UserCredential cred = await _firebaseAuth.signInWithCredential(credentials);
      AppUser user = AppUser()
        ..email = cred.user!.email
        ..name = cred.user!.displayName
        ..id = cred.user!.uid
        ..phone = null;
      await _db.collection("users").doc(user.id).set(user.toJSON(), SetOptions(merge: true));
      return true;

    }
    else
    {
      return "Sign-in cancelled";
    }
  } on FirebaseAuthException catch (e) {
    return e.message ?? e.code;
  }
  catch (e) {
    return e.toString();
  }

}
Future<void> signOut() => _firebaseAuth.signOut();
}