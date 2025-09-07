import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  // ignore: use_super_parameters
  const AboutUsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Us'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Our Mission',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Empowering Communities to Manage E-Waste Responsibly\n\n'
              'Our mission is to create a cleaner, greener future by making e-waste recycling '
              'easy, accessible, and educational. We believe every device deserves a second life '
              '— or a safe disposal — to protect our planet and conserve resources.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Text(
              'What We Do',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 8),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BulletPoint(text: 'Educate users about the environmental impact of e-waste and benefits of recycling.'),
                BulletPoint(text: 'Provide tools and easy steps for locating recycling centers and scheduling pickups.'),
                BulletPoint(text: 'Promote sustainable habits through tips, tutorials, and community challenges.'),
                BulletPoint(text: 'Partner with certified recycling organizations for secure and responsible e-waste processing.'),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Why E-Waste Matters',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Electronic waste contains valuable materials like gold, silver, and rare earth metals but '
              'also toxic substances such as lead and mercury. Improper disposal harms the environment and human health. '
              'Our app helps you recycle safely and responsibly.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Text(
              'Our Vision',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'We envision a world where e-waste is minimized, valuable materials are recovered, and communities thrive '
              'in an environmentally safe way.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Text(
              'Join Our Community',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Get involved, share your stories, and be part of a movement driving positive change. Together, '
              'we can reduce e-waste and protect the planet for future generations.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'Contact us: support@ewastemgmtapp.com',
                style: TextStyle(color: Colors.grey[700], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BulletPoint extends StatelessWidget {
  final String text;
  // ignore: use_super_parameters
  const BulletPoint({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 20, height: 1.4)),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
