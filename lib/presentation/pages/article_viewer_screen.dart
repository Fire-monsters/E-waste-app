import 'package:flutter/material.dart';

class ArticleViewerScreen extends StatelessWidget {
  const ArticleViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Education Detail Screen'
            '\n This is where detailed educational content will be displayed.'
        ),
      ),
    );
  }
}