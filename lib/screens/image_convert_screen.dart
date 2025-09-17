import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../providers/app_state_provider.dart';
import '../services/image_service.dart';
import '../widgets/image_preview_card.dart';

class ImageConvertScreen extends StatefulWidget {
  const ImageConvertScreen({super.key});

  @override
  State<ImageConvertScreen> createState() => _ImageConvertScreenState();
}

class _ImageConvertScreenState extends State<ImageConvertScreen> {
  final _qualityController = TextEditingController(text: '90');
  
  String _targetFormat = 'jpg';
  double _qualitySlider = 90.0;
  bool _customQuality = false;

  @override
  void dispose() {
    _qualityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Format Convert',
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
                    
                    // Convert Options
                    _buildConvertOptionsCard(),
                    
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

  Widget _buildConvertOptionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Conversion Options',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Target Format Selection
            Text(
              'Target Format',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ImageService.getConversionFormats().map((format) {
                return ChoiceChip(
                  label: Text(format.toUpperCase()),
                  selected: _targetFormat == format,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _targetFormat = format;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 16),
            
            // Quality Settings (for JPEG)
            if (_targetFormat == 'jpg') ...[
              CheckboxListTile(
                title: const Text('Custom Quality'),
                subtitle: const Text('Adjust JPEG compression quality'),
                value: _customQuality,
                onChanged: (value) {
                  setState(() {
                    _customQuality = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              
              if (_customQuality) ...[
                const SizedBox(height: 8),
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
              ],
            ],
            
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
                      _getFormatInfo(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getFormatInfo() {
    switch (_targetFormat) {
      case 'jpg':
        return 'JPEG: Best for photos with many colors. Smaller file size but lossy compression.';
      case 'png':
        return 'PNG: Best for images with transparency or few colors. Lossless compression.';
      case 'bmp':
        return 'BMP: Uncompressed format. Large file size but perfect quality.';
      case 'gif':
        return 'GIF: Best for simple graphics and animations. Limited to 256 colors.';
      default:
        return 'Select a format to see information.';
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
            : const Icon(Icons.transform_outlined),
        label: Text(appState.isProcessing 
            ? 'Converting...' 
            : 'Convert to ${_targetFormat.toUpperCase()}'),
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
              appState.processingStatus ?? 'Converting image...',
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
                  'Converted Images',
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

      if (_targetFormat == 'jpg' && _customQuality) {
        final quality = _qualitySlider.round();
        appState.updateProcessingStatus('Converting to JPEG with $quality% quality...');
        processedImage = await ImageService.convertFormatWithQuality(
          appState.selectedImage!,
          _targetFormat,
          quality,
        );
      } else {
        appState.updateProcessingStatus('Converting to ${_targetFormat.toUpperCase()}...');
        processedImage = await ImageService.convertFormat(
          appState.selectedImage!,
          _targetFormat,
        );
      }

      if (processedImage != null) {
        appState.updateProcessingStatus('Saving converted image...');
        appState.addProcessedImage(processedImage);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Image converted to ${_targetFormat.toUpperCase()} successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error converting image: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      appState.setProcessing(false);
    }
  }
}
