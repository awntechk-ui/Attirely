// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'Common_Screens/UI/splash_screen.dart';
// import 'Common_Screens/controllers/notification_controller.dart';
// import 'app_routes.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // ✅ Step 1: Initialize notification channels
//   await NotificationController.initialize();
//
//   // ✅ Step 2: Set up listeners
//   await NotificationController.setListeners();
//   SystemChrome.setEnabledSystemUIMode(
//     SystemUiMode.edgeToEdge,
//   );
//
//   runApp(const AttirelyApp());
// }
//
// class AttirelyApp extends StatelessWidget {
//   const AttirelyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Attirely',
//       theme: ThemeData(
//         useMaterial3: true,
//         scaffoldBackgroundColor: Colors.black,
//       ),
//
//       home: const SplashScreen(),
//       routes: AppRoutes.routes,
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'Common_Screens/UI/splash_screen.dart';
import 'Common_Screens/controllers/notification_controller.dart';
import 'app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification channels
  await NotificationController.initialize();

  // Set up notification listeners
  await NotificationController.setListeners();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const AttirelyApp());
}

class AttirelyApp extends StatelessWidget {
  const AttirelyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(423.5, 941.2),
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Attirely',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.black,
          ),
          home: const SplashScreen(),
          routes: AppRoutes.routes,
        );
      },
    );
  }
}
