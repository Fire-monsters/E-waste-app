import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('E-Waste'),
      automaticallyImplyLeading: false,
      actions: [
        IconButton(icon: const Icon(Icons.notifications), 
        onPressed: () {
          // Implement notification functionality
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const Text('Notifications are not implemented yet'),
            duration: const Duration(seconds: 1),
            backgroundColor: Colors.grey,
            behavior: SnackBarBehavior.fixed,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            ),
          );
        }),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              builder: (BuildContext context) {
                return SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ListTile(
                        leading: const Icon(Icons.settings),
                        title: const Text('Settings'),
                        onTap: () {
                          Navigator.pop(context); // Close the bottom sheet
                          // Navigate to settings
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Profile'),
                        onTap: () {
                          Navigator.pop(context); // Close the bottom sheet
                          //Navigate to profile
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.info),
                        title: const Text('About Us'),
                        onTap: () {
                          Navigator.pop(context); // Close the bottom sheet
                          //Navigate to about us
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.help),
                        title: const Text('Help'),
                        onTap: () {
                          Navigator.pop(context); // Close the bottom sheet
                          //Navigate to help
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Log Out'),
                        onTap: () {
                          Navigator.pop(context); // Close the bottom sheet
                          //Implement logout functionality
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
