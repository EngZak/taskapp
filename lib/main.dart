import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskapp/helpers/fcm_helper.dart';
import 'package:taskapp/helpers/local_notification_helper.dart';
import 'package:taskapp/theme/app_theme.dart';
import 'package:taskapp/viewmodels/notes/notes_vm.dart';
import 'package:taskapp/viewmodels/projects/projects_vm.dart';
import 'package:taskapp/viewmodels/projects/projects_vm.dart';
import 'package:taskapp/viewmodels/projects_details/project_details_vm.dart';
import 'package:taskapp/viewmodels/tasks/add_edit_task_vm.dart';
import 'package:taskapp/viewmodels/users/users_vm.dart';
import 'package:taskapp/views/screens/add_edit_task_screen.dart';
import 'package:taskapp/views/screens/add_new_project_screen.dart';
import 'package:taskapp/views/screens/home_screen.dart';
import 'package:taskapp/views/screens/login_screen.dart';
import 'package:taskapp/views/screens/notes_screen.dart';
import 'package:taskapp/views/screens/project_details_screen.dart';
import 'package:taskapp/views/screens/register_screen.dart';
import 'package:taskapp/views/screens/splash_screen.dart';
import 'package:taskapp/views/screens/test_local_screen.dart';

import 'firebase_options.dart';

Future<void> fcmBackgroundListener(RemoteMessage message)async{

}
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


void main() async{
  WidgetsFlutterBinding.ensureInitialized();


  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FCMHelper fcm = FCMHelper()..initFCM();
  // the same as below
  // FCMHelper helper = FCMHelper();
  // helper.initFCM();

FirebaseMessaging.onBackgroundMessage(fcmBackgroundListener);

LocalNotificationHelper localNotificationHelper = LocalNotificationHelper();
localNotificationHelper.initLocalNotifications();
  runApp( MyApp());
}

class MyApp extends StatelessWidget {
   MyApp({super.key});

  String  projectId = '';

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => UsersVm()),
          BlocProvider(create: (ctx) => ProjectsVm()..loadProjectsOnce()),
          BlocProvider(create: (_) => NotesVm()),
          BlocProvider(create: (_) => ProjectDetailsVm(projectId),),

        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TaskFlow',
          theme: AppTheme.lightTheme,
          initialRoute: '/splash',
          routes: {
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/home': (_) => const HomeScreen(),
            '/splash': (_) => const SplashScreen(),
            '/project_details': (_) =>  ProjectDetailsScreen(projectId: projectId,),
            // '/project_details': (context) {
            //   final projectId = ModalRoute.of(context)!.settings.arguments as String;
            //   return ProjectDetailsScreen(projectId: projectId);
            // },
            //'/add_task': (_) => const AddEditTaskScreen(),
            '/addProject': (_) => AddNewProjectScreen(),
            '/notes': (_) => NotesScreen(),
            '/local': (_) => TestLocalScreen(),
            // Other screens to be added

      },

    )
    );
  }
}
