import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

class ImageService {
  /// Get image dimensions from file
  static Future<Map<String, int>> getImageDimensions(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }
    
    return {
      'width': image.width,
      'height': image.height,
    };
  }

  /// Get image file size in MB
  static Future<double> getImageFileSize(File imageFile) async {
    final bytes = await imageFile.length();
    return bytes / (1024 * 1024); // Convert to MB
  }

  /// Resize image by specific dimensions
  static Future<File> resizeByDimensions(File imageFile, int width, int height) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final resized = img.copyResize(image, width: width, height: height);
    return await _saveProcessedImage(resized, imageFile, 'resized_${width}x$height');
  }

  /// Resize image by width while maintaining aspect ratio
  static Future<File> resizeByWidth(File imageFile, int width) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final resized = img.copyResize(image, width: width);
    return await _saveProcessedImage(resized, imageFile, 'resized_w$width');
  }

  /// Resize image by height while maintaining aspect ratio
  static Future<File> resizeByHeight(File imageFile, int height) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final resized = img.copyResize(image, height: height);
    return await _saveProcessedImage(resized, imageFile, 'resized_h$height');
  }

  /// Resize image to target file size (approximate)
  static Future<File> resizeByFileSize(File imageFile, double targetSizeKB) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final currentSizeKB = bytes.length / 1024;
    
    if (currentSizeKB <= targetSizeKB) {
      // Image is already smaller than target, return copy
      return await _saveProcessedImage(image, imageFile, 'size_optimized');
    }

    // Calculate scale factor based on file size ratio
    final sizeRatio = targetSizeKB / currentSizeKB;
    final scaleFactor = (sizeRatio * 0.8).clamp(0.1, 1.0); // Conservative scaling
    
    final newWidth = (image.width * scaleFactor).round();
    final newHeight = (image.height * scaleFactor).round();
    
    final resized = img.copyResize(image, width: newWidth, height: newHeight);
    
    // Try different quality levels to get closer to target size
    for (int quality = 85; quality >= 50; quality -= 10) {
      final testFile = await _saveProcessedImage(
        resized, 
        imageFile, 
        'size_${targetSizeKB}KB_q$quality',
        quality: quality,
      );
      
      final testSizeMB = await getImageFileSize(testFile);
      final testSizeKB = testSizeMB * 1024;
      
      if (testSizeKB <= targetSizeKB * 1.1) { // Allow 10% tolerance
        return testFile;
      }
      
      // Delete test file if it doesn't meet criteria
      if (await testFile.exists()) {
        await testFile.delete();
      }
    }
    
    // If we can't achieve target size, return the most compressed version
    return await _saveProcessedImage(
      resized, 
      imageFile, 
      'size_${targetSizeKB}KB_compressed',
      quality: 50,
    );
  }

  /// Compress image with specified quality (1-100)
  static Future<File> compressImage(File imageFile, int quality) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    return await _saveProcessedImage(
      image, 
      imageFile, 
      'compressed_q$quality',
      quality: quality,
    );
  }

  /// Compress image to target file size
  static Future<File> compressToTargetSize(File imageFile, double targetSizeMB) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final currentSizeMB = bytes.length / (1024 * 1024);
    
    if (currentSizeMB <= targetSizeMB) {
      return await _saveProcessedImage(image, imageFile, 'already_compressed');
    }

    // Try different quality levels to achieve target size
    for (int quality = 90; quality >= 10; quality -= 10) {
      final testFile = await _saveProcessedImage(
        image, 
        imageFile, 
        'compressed_${targetSizeMB}MB_q$quality',
        quality: quality,
      );
      
      final testSizeMB = await getImageFileSize(testFile);
      
      if (testSizeMB <= targetSizeMB * 1.05) { // Allow 5% tolerance
        return testFile;
      }
      
      // Delete test file if it doesn't meet criteria
      if (await testFile.exists()) {
        await testFile.delete();
      }
    }
    
    // Return the most compressed version if target can't be achieved
    return await _saveProcessedImage(
      image, 
      imageFile, 
      'max_compressed_${targetSizeMB}MB',
      quality: 10,
    );
  }

  /// Convert image format
  static Future<File> convertFormat(File imageFile, String targetFormat) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final originalName = path.basenameWithoutExtension(imageFile.path);
    final tempDir = await getTemporaryDirectory();
    
    String newExtension;
    Uint8List? encodedImage;
    
    switch (targetFormat.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        newExtension = '.jpg';
        encodedImage = img.encodeJpg(image, quality: 90);
        break;
      case 'png':
        newExtension = '.png';
        encodedImage = img.encodePng(image);
        break;
      case 'bmp':
        newExtension = '.bmp';
        encodedImage = img.encodeBmp(image);
        break;
      case 'gif':
        newExtension = '.gif';
        encodedImage = img.encodeGif(image);
        break;
      default:
        throw Exception('Unsupported format: $targetFormat');
    }

    if (encodedImage == null) {
      throw Exception('Failed to encode image to $targetFormat');
    }

    final outputPath = path.join(
      tempDir.path, 
      '${originalName}_converted$newExtension',
    );

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedImage);
    
    return outputFile;
  }

  /// Convert image format with custom quality (for JPEG)
  static Future<File> convertFormatWithQuality(
    File imageFile, 
    String targetFormat, 
    int quality,
  ) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception('Unable to decode image');
    }

    final originalName = path.basenameWithoutExtension(imageFile.path);
    final tempDir = await getTemporaryDirectory();
    
    String newExtension;
    Uint8List? encodedImage;
    
    switch (targetFormat.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        newExtension = '.jpg';
        encodedImage = img.encodeJpg(image, quality: quality);
        break;
      case 'png':
        newExtension = '.png';
        encodedImage = img.encodePng(image);
        break;
      case 'bmp':
        newExtension = '.bmp';
        encodedImage = img.encodeBmp(image);
        break;
      case 'gif':
        newExtension = '.gif';
        encodedImage = img.encodeGif(image);
        break;
      default:
        throw Exception('Unsupported format: $targetFormat');
    }

    if (encodedImage == null) {
      throw Exception('Failed to encode image to $targetFormat');
    }

    final outputPath = path.join(
      tempDir.path, 
      '${originalName}_converted_q${quality}$newExtension',
    );

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedImage);
    
    return outputFile;
  }

  /// Save processed image to temporary directory
  static Future<File> _saveProcessedImage(
    img.Image image, 
    File originalFile, 
    String suffix, {
    int quality = 85,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final originalName = path.basenameWithoutExtension(originalFile.path);
    final extension = path.extension(originalFile.path).toLowerCase();
    
    final outputPath = path.join(
      tempDir.path, 
      '${originalName}_$suffix$extension',
    );

    Uint8List? encodedImage;
    
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        encodedImage = img.encodeJpg(image, quality: quality);
        break;
      case '.png':
        encodedImage = img.encodePng(image);
        break;
      default:
        // Default to JPEG for unknown formats
        encodedImage = img.encodeJpg(image, quality: quality);
    }

    if (encodedImage == null) {
      throw Exception('Failed to encode image');
    }

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedImage);
    
    return outputFile;
  }

  /// Get supported image formats
  static List<String> getSupportedFormats() {
    return ['.jpg', '.jpeg', '.png', '.bmp', '.gif'];
  }

  /// Check if file is a supported image format
  static bool isSupportedFormat(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    return getSupportedFormats().contains(extension);
  }

  /// Get image info including dimensions and file size
  static Future<Map<String, dynamic>> getImageInfo(File imageFile) async {
    final dimensions = await getImageDimensions(imageFile);
    final fileSize = await getImageFileSize(imageFile);
    final fileName = path.basename(imageFile.path);
    final extension = path.extension(imageFile.path);
    
    return {
      'fileName': fileName,
      'extension': extension,
      'width': dimensions['width'],
      'height': dimensions['height'],
      'fileSizeMB': fileSize,
      'aspectRatio': dimensions['width']! / dimensions['height']!,
    };
  }

  /// Get supported conversion formats
  static List<String> getConversionFormats() {
    return ['jpg', 'png', 'bmp', 'gif'];
  }

  /// Request storage permission
  static Future<bool> _requestStoragePermission() async {
    // For Android 13+ (API 33+), we need different permissions
    if (Platform.isAndroid) {
      // Check Android version and request appropriate permissions
      var status = await Permission.photos.status;
      if (!status.isGranted) {
        status = await Permission.photos.request();
      }
      
      // If photos permission is denied, try storage permission for older Android versions
      if (!status.isGranted) {
        var storageStatus = await Permission.storage.status;
        if (!storageStatus.isGranted) {
          storageStatus = await Permission.storage.request();
        }
        return storageStatus.isGranted;
      }
      
      return status.isGranted;
    }
    
    // For iOS
    var status = await Permission.photos.status;
    if (!status.isGranted) {
      status = await Permission.photos.request();
    }
    return status.isGranted;
  }

  /// Save image to gallery in Pictures/Utilix folder
  static Future<bool> saveImageToGallery(File imageFile) async {
    if (await _requestStoragePermission()) {
      final bytes = await imageFile.readAsBytes();
      final result = await ImageGallerySaver.saveImage(
        bytes,
        name: 'utilix_${DateTime.now().millisecondsSinceEpoch}',
        isReturnImagePathOfIOS: true,
      );
      return result['isSuccess'] ?? false;
    }
    return false;
  }
}
