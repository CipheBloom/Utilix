import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../models/tool_category.dart';
import '../screens/image_tools_screen.dart';
import '../screens/about_screen.dart';
import '../widgets/tool_category_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    
    final toolCategories = [
      ToolCategory(
        id: 'image_tools',
        title: 'Image Tools',
        description: 'Resize, compress, and manipulate images',
        icon: Icons.image_outlined,
        color: Colors.blue,
        toolCount: 3,
      ),
      ToolCategory(
        id: 'text_tools',
        title: 'Text Tools',
        description: 'Text formatting and conversion utilities',
        icon: Icons.text_fields_outlined,
        color: Colors.green,
        toolCount: 0,
        isComingSoon: true,
      ),
      ToolCategory(
        id: 'file_tools',
        title: 'File Tools',
        description: 'File conversion and management',
        icon: Icons.folder_outlined,
        color: Colors.orange,
        toolCount: 0,
        isComingSoon: true,
      ),
      ToolCategory(
        id: 'dev_tools',
        title: 'Developer Tools',
        description: 'Code formatting and development utilities',
        icon: Icons.code_outlined,
        color: Colors.purple,
        toolCount: 0,
        isComingSoon: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Utilix',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => appState.toggleTheme(),
            icon: Icon(
              appState.themeMode == ThemeMode.light
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            tooltip: 'Toggle theme',
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AboutScreen(),
              ),
            ),
            icon: const Icon(Icons.info_outlined),
            tooltip: 'About',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to Utilix',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your all-in-one utility toolkit',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Tool Categories',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: toolCategories.length,
                  itemBuilder: (context, index) {
                    final category = toolCategories[index];
                    return ToolCategoryCard(
                      category: category,
                      onTap: () => _navigateToCategory(context, category),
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

  void _navigateToCategory(BuildContext context, ToolCategory category) {
    if (category.isComingSoon) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${category.title} coming soon!'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    switch (category.id) {
      case 'image_tools':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ImageToolsScreen(),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${category.title} not implemented yet'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }
}
