import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationHelper{

  FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  
  AndroidInitializationSettings androidSettings=  AndroidInitializationSettings("@mipmap/ic_launcher");
  DarwinInitializationSettings iosSettings=  DarwinInitializationSettings();
  AndroidNotificationDetails andDetails =  AndroidNotificationDetails("channel1", "default",channelDescription: "Default notifications",importance: Importance.high,priority: Priority.high);
  DarwinNotificationDetails iosDetails=  DarwinNotificationDetails();
  Future<void> initLocalNotifications()async{
    InitializationSettings settings=InitializationSettings(android: androidSettings,iOS: iosSettings);
    await plugin.initialize(settings);

  }

  // showAlert(){
  //   plugin.show(1, "Hello", "message.notification!.body", NotificationDetails(iOS: iosDetails,android: andDetails));
  // }
  Future<void> showSimple(String title,String body) async{
    await plugin.show(DateTime.now().millisecondsSinceEpoch.remainder(100000), title, body, NotificationDetails(iOS: iosDetails,android: andDetails),);
  }

}