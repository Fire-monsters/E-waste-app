import 'package:e_waste_app/data/auth_service.dart'; // Import AuthService
import 'package:e_waste_app/presentation/controllers/pickup_controller.dart';
// ignore: unused_import
import 'package:e_waste_app/presentation/pages/splash_screen.dart';
import 'package:e_waste_app/routes/app_pages.dart';
import 'package:e_waste_app/routes/app_routes.dart' show Routes;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'data/education_api_service.dart';
import 'data/remote/api_client.dart';
import 'data/remote/dio_client.dart';
import 'data/remote/ewaste_remote_data_source.dart';
import 'domain/repositories/education_repository.dart';
import 'domain/repositories/ewaste_repository.dart';
import 'infra/repositories/education_repository_impl.dart';
import 'infra/repositories/ewaste_repository_impl.dart';
import 'firebase_options.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/education_controller.dart';
import 'presentation/controllers/home_controller.dart';
import 'presentation/controllers/request_controller.dart';
import 'presentation/controllers/request_history_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   await GetStorage.init(); // Initialize local storage

  // Register all dependencies and controllers here.
  Get.put(AuthService());
  Get.put(AuthController());

  // Education dependencies
  Get.lazyPut(() => EducationApiService());
  Get.lazyPut<EducationRepository>(() => EducationRepositoryImpl());

  // E-waste dependencies
  Get.lazyPut<ApiClient>(() => DioClient("http://10.7.0.67:5000"));
  Get.lazyPut<EwasteRemoteDataSource>(
    () => EwasteRemoteDataSourceImpl(Get.find<ApiClient>()),
  );
  Get.lazyPut<EwasteRepository>(
    () => EwasteRepositoryImpl(Get.find<EwasteRemoteDataSource>()),
  );

  // Controllers
  Get.put(HomeController(Get.find<EwasteRepository>()));
  Get.put(EducationController());
  Get.lazyPut(() => PickupController(Get.find<EwasteRepository>()));
  Get.lazyPut(() => RequestController());

  Get.put(RequestHistoryController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Waste App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.green,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // Use the home property with your splash screen
      // home: const SplashScreen(),
      initialRoute: Routes.splash,
      getPages: AppPages.routes,

      // Global error handling
      unknownRoute: GetPage(
        name: '/notfound',
        page: () => const Scaffold(body: Center(child: Text('Page not found'))),
      ),
    );
  }
}
