import 'package:e_waste_app/bindings/home_binding.dart';
import 'package:e_waste_app/bindings/items_binding.dart';
import 'package:e_waste_app/presentation/pages/admin_home_screen.dart';
import 'package:e_waste_app/presentation/pages/home_screen.dart';
import 'package:e_waste_app/presentation/pages/items_page.dart';
import 'package:e_waste_app/presentation/pages/login_screen.dart';
import 'package:e_waste_app/presentation/pages/register_screen.dart';
import 'package:e_waste_app/presentation/pages/pickup_page.dart';
import 'package:e_waste_app/presentation/pages/splash_screen.dart';
import 'package:get/get.dart';

import '../bindings/app_bindings.dart' hide ItemsBinding;
import '../bindings/profile_binding.dart';
import '../data/auth_binding.dart';
import '../presentation/pages/about_us_screen.dart';
import '../presentation/pages/account_selection_screen.dart';
import '../presentation/pages/edu_content_screen.dart';
import '../presentation/pages/ewaste_request_screen.dart';
import '../presentation/pages/map_view_screen.dart';
import '../presentation/pages/profile_screen.dart';
import '../presentation/pages/request_history_screen.dart';
import '../presentation/pages/settings_page.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = Routes.splash;

  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.login, 
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.register, 
      page: () => const RegisterScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.pickup,
      page: () => const PickupPage(),
    ),
    GetPage(
      name: Routes.items,
      page: () => const ItemsPage(),
      binding: ItemsBinding(), // This line is correct, assuming ItemsBinding is a class that extends Bindings
    ),
    GetPage(
      name: Routes.aboutUs,
      page: () => const AboutUsScreen(),
    ),
    GetPage(
      name: Routes.settings, 
    page: () => const SettingsScreen(),
    ),
        // Map view route
    GetPage(
      name: Routes.mapView,
      page: () => const MapViewScreen(),
      binding: MapBindings(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // E-waste request route
    GetPage(
      name: Routes.ewasteRequest,
      page: () => const EwasteRequestScreen(),
      binding: RequestBindings(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: Routes.requestHistory,
      page: () => const RequestHistoryScreen(),
      binding: RequestBindings(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    // Education content route
    GetPage(
      name: Routes.education,
      page: () => EduContentScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.adminHome,
      page: () => const AdminHomeScreen(),
    ),

    GetPage(
      name: Routes.accSelection, 
      page: () => const AccountSelectionScreen()),


  ];
}
