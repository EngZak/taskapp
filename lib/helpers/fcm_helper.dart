import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:taskapp/helpers/local_notification_helper.dart';

import '../main.dart';
import '../views/screens/task_details_screen.dart';

class FCMHelper{
   FirebaseMessaging fcm=FirebaseMessaging.instance;
   LocalNotificationHelper _local = LocalNotificationHelper();


  Future<void> initFCM()async{
    await fcm.requestPermission(
        alert: true,
        sound: true,
        badge: true,
  );
    String? appToken= await fcm.getToken();
    print("the Device Token is $appToken");
    handleFCM();

}

void handleFCM(){
    // a state when app is open another state when app is behind other apps not open but also not close stand by

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async{
    RemoteNotification? notification = message.notification;
    if (notification != null) {
      await _local.showSimple(
        notification.title ?? "Notification",
        notification.body ?? "",
      );
    }

  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    String projectId = message.data['project_id'];
    String taskId = message.data['task_id'];

    navigatorKey.currentState?.push(MaterialPageRoute(
      builder: (_) => TaskDetailsScreen(
        projectId: projectId,
        taskId: taskId,
      ),
    ));
  });


}

  // Future<void> sendFCM({
  //   required String token,
  //   required String title,
  //   required String body,
  //   Map<String, dynamic>? data,
  // }) async {
  //   await FirebaseMessaging.instance.sendMessage(
  //     to: token,
  //     data: data ?? {},
  //     notification: RemoteNotification(
  //       title: title,
  //       body: body,
  //     ),
  //   );
  // }


}