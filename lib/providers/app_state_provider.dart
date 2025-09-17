import 'package:flutter/material.dart';
import 'dart:io';

class AppStateProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  File? _selectedImage;
  bool _isProcessing = false;
  String? _processingStatus;
  List<File> _processedImages = [];

  // Getters
  ThemeMode get themeMode => _themeMode;
  File? get selectedImage => _selectedImage;
  bool get isProcessing => _isProcessing;
  String? get processingStatus => _processingStatus;
  List<File> get processedImages => _processedImages;

  // Theme management
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    notifyListeners();
  }

  // Image management
  void setSelectedImage(File? image) {
    _selectedImage = image;
    notifyListeners();
  }

  void clearSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // Processing status
  void setProcessing(bool processing, [String? status]) {
    _isProcessing = processing;
    _processingStatus = status;
    notifyListeners();
  }

  void updateProcessingStatus(String status) {
    _processingStatus = status;
    notifyListeners();
  }

  // Processed images management
  void addProcessedImage(File image) {
    _processedImages.add(image);
    notifyListeners();
  }

  void clearProcessedImages() {
    _processedImages.clear();
    notifyListeners();
  }

  void removeProcessedImage(File image) {
    _processedImages.remove(image);
    notifyListeners();
  }
}
