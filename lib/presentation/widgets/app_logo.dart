// filepath: /home/jjemba/Alpha_pjts/e-waste-app/mobile-app/e_waste_app/lib/presentation/widgets/app_logo.dart
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.recycling_rounded,
        size: 90,
        color: Colors.lightGreen,
      ),
      //   'assets/icon/waste_logo.png',
      //   width: 120,
      //   height: 120,
      //   fit: BoxFit.contain,
      // ),

      // child: Image.asset(
      //   'assets/icon/e_waste_logo.png',
      //   errorBuilder: (context, error, stackTrace) {
      //     debugPrint('Error loading image: $error');
      //     return Container(
      //       color: Colors.white,
      //       child: const Icon(
      //         Icons.recycling_rounded, 
      //         size: 90, 
      //         color: Colors.lightGreen
      //         ),
      //     );
      //   },
      // ),
    );
  }
}
