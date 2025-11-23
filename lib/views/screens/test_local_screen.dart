import 'package:flutter/material.dart';
import 'package:taskapp/helpers/local_notification_helper.dart';

class TestLocalScreen extends StatelessWidget {
  const TestLocalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: ElevatedButton(onPressed: (){
      LocalNotificationHelper helper = LocalNotificationHelper();
      helper.showSimple("Hello", "This is a local notification");

      }
          , child: Text("click")),),
    );
  }
}
