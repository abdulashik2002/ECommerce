import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ashik_ecommerce/app/bindings/app_bindings.dart';
import 'package:get_storage/get_storage.dart';
import 'package:ashik_ecommerce/app/theme/app_theme.dart';
import 'package:ashik_ecommerce/app/modules/theme/controllers/theme_controller.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ashik_ecommerce/app/routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await GetStorage.init();
  // Register ThemeController before building the app, since the app's themeMode depends on it
  Get.put<ThemeController>(ThemeController(), permanent: true);
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDpoayFt8k4DnXozXL5g3gQj1JDYiigJYE",
        appId: "1:392985246075:android:79bec4be11e47f7b3ae5de",
        messagingSenderId: "392985246075",
        projectId: "ashik-ecommerce",
      ),
    );
  }
  // Register all DI since we'll use router-based MaterialApp
  AppBindings().dependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ThemeController themeController = Get.find<ThemeController>();
      return GetMaterialApp.router(
      title: 'Ashik E-Commerce',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeController.themeMode.value,
      routerDelegate: appRouter.routerDelegate,
      routeInformationParser: appRouter.routeInformationParser,
      routeInformationProvider: appRouter.routeInformationProvider,
    );
    });
  }
}

