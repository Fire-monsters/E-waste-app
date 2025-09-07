import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/educational_content.dart';
import '../controllers/education_controller.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/article_reader_widget.dart';

class EducationDetailScreen extends StatelessWidget {
  final String contentId;

  const EducationDetailScreen({super.key, required this.contentId});

  @override
  Widget build(BuildContext context) {
    final educationController = Get.find<EducationController>();
    
    return Obx(() {
      final content = educationController.educationalContent
          .firstWhereOrNull((item) => item.id == contentId);
      
      if (content == null) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            title: const Text('Content Not Found'),
          ),
          body: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'Content not found',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'The requested educational content could not be found.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          title: Text(
            content.type == ContentType.video ? 'Video' : 'Article',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                Share.share(
                  'Check out this ${content.type.toString().split('.').last}: ${content.title}\n${content.contentUrl}',
                  subject: content.title,
                );
              },
              tooltip: 'Share content',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Content title
              Text(
                content.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              
              // Content description
              Text(
                content.description,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              
              // Content viewer based on type
              if (content.type == ContentType.video)
                VideoPlayerWidget(
                  videoUrl: content.contentUrl,
                  title: content.title,
                )
              else
                ArticleReaderWidget(
                  title: content.title,
                  description: content.description,
                  articleUrl: content.contentUrl,
                  // author: content.author,
                  publishDate: content.publishDate.toIso8601String(), 
                  author: '',
                ),
              
              const SizedBox(height: 24),
              
              // Additional content metadata
              _buildMetadataCard(content),
            ],
          ),
        ),
      );
    });
  }
  
  Widget _buildMetadataCard(EducationalContent content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Content Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Type', content.type.toString().split('.').last.toUpperCase()),
          _buildDetailRow('Author', content.author ?? 'Unknown'),
          _buildDetailRow('Published', _formatDate(content.publishDate)),
          _buildDetailRow('Level', content.difficultyLevel.toUpperCase()),
          if (content.duration != null && content.type == ContentType.video)
            _buildDetailRow('Duration', _formatDuration(content.duration!.inSeconds)),
        ],
      ),
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Text(
            ': ',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
  
  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${secs}s';
    } else {
      return '${minutes}m ${secs}s';
    }
  }
}
