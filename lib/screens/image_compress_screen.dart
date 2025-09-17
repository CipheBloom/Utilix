import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../providers/app_state_provider.dart';
import '../services/image_service.dart';
import '../widgets/image_preview_card.dart';

class ImageCompressScreen extends StatefulWidget {
  const ImageCompressScreen({super.key});

  @override
  State<ImageCompressScreen> createState() => _ImageCompressScreenState();
}

class _ImageCompressScreenState extends State<ImageCompressScreen> {
  final _qualityController = TextEditingController(text: '80');
  final _targetSizeController = TextEditingController();
  
  String _compressMode = 'quality'; // quality, target_size
  double _qualitySlider = 80.0;

  @override
  void dispose() {
    _qualityController.dispose();
    _targetSizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Image Compress',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (appState.selectedImage != null)
                IconButton(
                  onPressed: () => _clearImage(appState),
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear image',
                ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Selection Section
                  _buildImageSelectionSection(appState),
                  
                  if (appState.selectedImage != null) ...[
                    const SizedBox(height: 24),
                    
                    // Image Preview
                    ImagePreviewCard(
                      imageFile: appState.selectedImage!,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Compress Options
                    _buildCompressOptionsCard(),
                    
                    const SizedBox(height: 24),
                    
                    // Process Button
                    _buildProcessButton(appState),
                  ],
                  
                  // Processing Status
                  if (appState.isProcessing) ...[
                    const SizedBox(height: 24),
                    _buildProcessingStatus(appState),
                  ],
                  
                  // Processed Images
                  if (appState.processedImages.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildProcessedImagesSection(appState),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSelectionSection(AppStateProvider appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Image',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: appState.isProcessing ? null : _pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(appState.selectedImage == null 
                    ? 'Choose Image' 
                    : 'Change Image'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompressOptionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compression Options',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Compression Mode Selection
            Text(
              'Compression Method',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Quality'),
                  selected: _compressMode == 'quality',
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _compressMode = 'quality';
                      });
                    }
                  },
                ),
                ChoiceChip(
                  label: const Text('Target Size'),
                  selected: _compressMode == 'target_size',
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _compressMode = 'target_size';
                      });
                    }
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Compression Controls
            _buildCompressionControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildCompressionControls() {
    if (_compressMode == 'quality') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quality: ${_qualitySlider.round()}%',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Slider(
            value: _qualitySlider,
            min: 10,
            max: 100,
            divisions: 18,
            label: '${_qualitySlider.round()}%',
            onChanged: (value) {
              setState(() {
                _qualitySlider = value;
                _qualityController.text = value.round().toString();
              });
            },
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Higher quality = larger file size. Lower quality = smaller file size.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _targetSizeController,
            decoration: const InputDecoration(
              labelText: 'Target File Size (MB)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.storage_outlined),
              helperText: 'Desired compressed file size',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'The app will automatically adjust quality to achieve the target file size.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildProcessButton(AppStateProvider appState) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: appState.isProcessing ? null : _processImage,
        icon: appState.isProcessing 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.compress_outlined),
        label: Text(appState.isProcessing ? 'Compressing...' : 'Compress Image'),
      ),
    );
  }

  Widget _buildProcessingStatus(AppStateProvider appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(
              appState.processingStatus ?? 'Compressing image...',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessedImagesSection(AppStateProvider appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Compressed Images',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => appState.clearProcessedImages(),
                  child: const Text('Clear All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...appState.processedImages.map((image) => 
              ImagePreviewCard(imageFile: image, isProcessed: true)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final appState = Provider.of<AppStateProvider>(context, listen: false);
        appState.setSelectedImage(file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting image: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _clearImage(AppStateProvider appState) {
    appState.clearSelectedImage();
    appState.clearProcessedImages();
  }

  Future<void> _processImage() async {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    if (appState.selectedImage == null) return;

    try {
      appState.setProcessing(true, 'Preparing image...');

      File? processedImage;

      if (_compressMode == 'quality') {
        final quality = _qualitySlider.round();
        appState.updateProcessingStatus('Compressing with $quality% quality...');
        processedImage = await ImageService.compressImage(
          appState.selectedImage!,
          quality,
        );
      } else {
        final targetSize = double.tryParse(_targetSizeController.text);
        if (targetSize == null || targetSize <= 0) {
          throw Exception('Please enter a valid target size');
        }
        
        appState.updateProcessingStatus('Compressing to ${targetSize}MB...');
        processedImage = await ImageService.compressToTargetSize(
          appState.selectedImage!,
          targetSize,
        );
      }

      if (processedImage != null) {
        appState.updateProcessingStatus('Saving compressed image...');
        appState.addProcessedImage(processedImage);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image compressed successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error compressing image: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      appState.setProcessing(false);
    }
  }
}
