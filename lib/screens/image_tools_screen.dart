import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../screens/image_resize_screen.dart';
import '../screens/image_compress_screen.dart';
import '../screens/image_convert_screen.dart';
import '../widgets/tool_card.dart';

class ImageToolsScreen extends StatelessWidget {
  const ImageToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final imageTools = [
      {
        'id': 'resize',
        'title': 'Image Resize',
        'description': 'Resize images by dimensions, width, height, or file size',
        'icon': Icons.photo_size_select_large_outlined,
        'color': Colors.blue,
      },
      {
        'id': 'compress',
        'title': 'Image Compress',
        'description': 'Reduce image file size while maintaining quality',
        'icon': Icons.compress_outlined,
        'color': Colors.green,
      },
      {
        'id': 'convert',
        'title': 'Format Convert',
        'description': 'Convert between different image formats',
        'icon': Icons.transform_outlined,
        'color': Colors.orange,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Image Tools',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Image Processing Tools',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select a tool to process your images',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: imageTools.length,
                  itemBuilder: (context, index) {
                    final tool = imageTools[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: ToolCard(
                        title: tool['title'] as String,
                        description: tool['description'] as String,
                        icon: tool['icon'] as IconData,
                        color: tool['color'] as Color,
                        isComingSoon: false,
                        onTap: () => _navigateToTool(context, tool['id'] as String),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToTool(BuildContext context, String toolId) {
    switch (toolId) {
      case 'resize':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ImageResizeScreen(),
          ),
        );
        break;
      case 'compress':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ImageCompressScreen(),
          ),
        );
        break;
      case 'convert':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ImageConvertScreen(),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This tool is not implemented yet!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }
}
