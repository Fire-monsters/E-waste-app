// import 'package:e_waste_app/data/auth_service.dart';
// import 'package:e_waste_app/data/models/app_user.dart';
// import 'package:e_waste_app/data/remote/ewaste_service.dart';
// import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
// import 'package:e_waste_app/presentation/controllers/ewaste_controller.dart';
// import 'package:e_waste_app/presentation/pages/home_screen.dart';
// import 'package:e_waste_app/presentation/widgets/custom_button.dart';
// import 'package:e_waste_app/presentation/pages/login_screen.dart';
// import 'package:e_waste_app/presentation/widgets/app_logo.dart';
// import 'package:e_waste_app/presentation/widgets/user_dashboard.dart';
// import 'package:e_waste_app/presentation/widgets/custom_textfield.dart';
// import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
// import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:get/get.dart';
// import '../lib/routes/app_routes.dart';

// void main() {
//   // These will be our fake Firebase services
//   late MockFirebaseAuth mockAuth;
//   late FakeFirebaseFirestore fakeFirestore;

//   // These are the services and controllers that use the fake Firebase services
//   late AuthService authService;
//   late EWasteService eWasteService;
//   late AuthController authController;
//   late EWasteController eWasteController;

//   setUp(() async {
//     // Initialize the fake services before each test
//     mockAuth = MockFirebaseAuth();
//     fakeFirestore = FakeFirebaseFirestore();

//     // Inject the fake services into our real services
//     // NOTE: This requires you to update AuthService and EWasteService
//     // to accept these dependencies in their constructors.
//     authService = AuthService(auth: mockAuth, firestore: fakeFirestore);
//     eWasteService = EWasteService(firestore: fakeFirestore);

//     // Use GetX to inject the services and controllers
//     Get.put<AuthService>(authService);
//     Get.put<EWasteService>(eWasteService);
//     Get.put<AuthController>(AuthController());
//     Get.put<EWasteController>(EWasteController());
//   });

//   tearDown(() {
//     // Reset GetX bindings after each test
//     Get.reset();
//   });

//   testWidgets('LoginScreen has email, password fields, and a login button',
//       (WidgetTester tester) async {
//     // Build the LoginScreen
//     await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

//     // Verify that the Login screen has the expected widgets.
//     expect(find.byType(AppLogo), findsOneWidget);
//     expect(find.widgetWithText(CustomTextField, 'Email'), findsOneWidget);
//     expect(find.widgetWithText(CustomTextField, 'Password'), findsOneWidget);
//     expect(find.widgetWithText(CustomButton, 'Login'), findsOneWidget);
//     expect(find.text("Don’t have an account? Sign Up"), findsOneWidget);
//   });

//   testWidgets('shows error snackbar when login fails', (WidgetTester tester) async {
//     // Arrange: Set up the mock to throw an error when login is attempted.
//     mockAuth.signInWithEmailAndPasswordFails('user-not-found');

//     // Build the LoginScreen.
//     await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

//     // Act: Enter text and tap the login button.
//     await tester.enterText(
//         find.widgetWithText(CustomTextField, 'Email'), 'test@test.com');
//     await tester.enterText(
//         find.widgetWithText(CustomTextField, 'Password'), 'password');
//     await tester.tap(find.widgetWithText(CustomButton, 'Login'));
//     await tester.pump(); // Let the UI update after the async call.

//     // Assert: Check if a snackbar with the error message is shown.
//     // (This assumes your AuthController shows a snackbar on error).
//     expect(Get.isSnackbarOpen, isTrue);
//     expect(find.textContaining('user-not-found'), findsOneWidget);
//   });

//   testWidgets('navigates to HomeScreen on successful login',
//       (WidgetTester tester) async {
//     // Arrange: Define the user that will be "logged in".
//     final mockUser = MockUser(
//       isAnonymous: false,
//       uid: 'test_uid',
//       email: 'test@test.com',
//       displayName: 'Test User',
//     );

//     // Arrange: When the AuthService tries to fetch user data from Firestore
//     // after a successful login, this is the data it will find.
//     await fakeFirestore.collection('users').doc(mockUser.uid).set(
//           EWasteUser(
//             uid: mockUser.uid,
//             name: mockUser.displayName!,
//             email: mockUser.email!,
//             role: 'user',
//           ).toMap(),
//         );

//     // Act: Build the app starting at the LoginScreen.
//     // We provide the destination page so Get.offAllNamed() can work.
//     await tester.pumpWidget(
//       GetMaterialApp(
//         home: const LoginScreen(),
//         getPages: [
//           GetPage(name: Routes.home, page: () => const HomeScreen()),
//         ],
//       ),
//     );

//     // Act: Enter credentials and tap the login button.
//     await tester.enterText(
//         find.widgetWithText(CustomTextField, 'Email'), 'test@test.com');
//     await tester.enterText(
//         find.widgetWithText(CustomTextField, 'Password'), 'password');
//     await tester.tap(find.widgetWithText(CustomButton, 'Login'));

//     // Act: Wait for all animations and futures to complete (login + navigation).
//     await tester.pumpAndSettle();

//     // Assert: Check that we have navigated to the HomeScreen.
//     expect(find.byType(HomeScreen), findsOneWidget);
//     expect(find.byType(LoginScreen), findsNothing);
//     expect(find.widgetWithText(AppBar, 'Welcome, Test User'), findsOneWidget);
//     expect(find.byType(UserDashboard), findsOneWidget);
//   });
// }
