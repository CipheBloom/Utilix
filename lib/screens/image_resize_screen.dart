import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../providers/app_state_provider.dart';
import '../services/image_service.dart';
import '../widgets/image_preview_card.dart';
import '../widgets/resize_options_card.dart';

class ImageResizeScreen extends StatefulWidget {
  const ImageResizeScreen({super.key});

  @override
  State<ImageResizeScreen> createState() => _ImageResizeScreenState();
}

class _ImageResizeScreenState extends State<ImageResizeScreen> {
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();
  final _sizeController = TextEditingController();
  
  String _resizeMode = 'dimensions'; // dimensions, width, height, size
  bool _maintainAspectRatio = true;
  int? _originalWidth;
  int? _originalHeight;
  double? _originalAspectRatio;

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    _sizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Image Resize',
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
                      width: _originalWidth,
                      height: _originalHeight,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Resize Options
                    ResizeOptionsCard(
                      resizeMode: _resizeMode,
                      maintainAspectRatio: _maintainAspectRatio,
                      widthController: _widthController,
                      heightController: _heightController,
                      sizeController: _sizeController,
                      originalWidth: _originalWidth,
                      originalHeight: _originalHeight,
                      onResizeModeChanged: (mode) {
                        setState(() {
                          _resizeMode = mode;
                        });
                      },
                      onAspectRatioChanged: (maintain) {
                        setState(() {
                          _maintainAspectRatio = maintain;
                        });
                      },
                      onWidthChanged: _onWidthChanged,
                      onHeightChanged: _onHeightChanged,
                    ),
                    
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
        label: Text(appState.isProcessing ? 'Processing...' : 'Resize Image'),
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
              appState.processingStatus ?? 'Processing image...',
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
                  'Processed Images',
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
        
        // Get image dimensions
        final dimensions = await ImageService.getImageDimensions(file);
        setState(() {
          _originalWidth = dimensions['width'];
          _originalHeight = dimensions['height'];
          _originalAspectRatio = _originalWidth! / _originalHeight!;
          
          // Set default values
          _widthController.text = _originalWidth.toString();
          _heightController.text = _originalHeight.toString();
        });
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
    setState(() {
      _originalWidth = null;
      _originalHeight = null;
      _originalAspectRatio = null;
      _widthController.clear();
      _heightController.clear();
      _sizeController.clear();
    });
  }

  void _onWidthChanged(String value) {
    if (_maintainAspectRatio && _originalAspectRatio != null && value.isNotEmpty) {
      final width = int.tryParse(value);
      if (width != null) {
        final height = (width / _originalAspectRatio!).round();
        _heightController.text = height.toString();
      }
    }
  }

  void _onHeightChanged(String value) {
    if (_maintainAspectRatio && _originalAspectRatio != null && value.isNotEmpty) {
      final height = int.tryParse(value);
      if (height != null) {
        final width = (height * _originalAspectRatio!).round();
        _widthController.text = width.toString();
      }
    }
  }

  Future<void> _processImage() async {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    if (appState.selectedImage == null) return;

    try {
      appState.setProcessing(true, 'Preparing image...');

      File? processedImage;

      switch (_resizeMode) {
        case 'dimensions':
          final width = int.tryParse(_widthController.text);
          final height = int.tryParse(_heightController.text);
          
          if (width == null || height == null) {
            throw Exception('Please enter valid width and height');
          }
          
          appState.updateProcessingStatus('Resizing to ${width}x$height...');
          processedImage = await ImageService.resizeByDimensions(
            appState.selectedImage!,
            width,
            height,
          );
          break;
          
        case 'width':
          final width = int.tryParse(_widthController.text);
          if (width == null) {
            throw Exception('Please enter valid width');
          }
          
          appState.updateProcessingStatus('Resizing to width $width...');
          processedImage = await ImageService.resizeByWidth(
            appState.selectedImage!,
            width,
          );
          break;
          
        case 'height':
          final height = int.tryParse(_heightController.text);
          if (height == null) {
            throw Exception('Please enter valid height');
          }
          
          appState.updateProcessingStatus('Resizing to height $height...');
          processedImage = await ImageService.resizeByHeight(
            appState.selectedImage!,
            height,
          );
          break;
          
        case 'size':
          final targetSize = double.tryParse(_sizeController.text);
          if (targetSize == null) {
            throw Exception('Please enter valid target size');
          }
          
          appState.updateProcessingStatus('Resizing to ${targetSize}MB...');
          processedImage = await ImageService.resizeByFileSize(
            appState.selectedImage!,
            targetSize,
          );
          break;
      }

      if (processedImage != null) {
        appState.updateProcessingStatus('Saving processed image...');
        appState.addProcessedImage(processedImage);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image resized successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing image: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      appState.setProcessing(false);
    }
  }
}
