import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  String _errorMessage = '';

  CameraController? get controller => _controller;
  List<CameraDescription>? get cameras => _cameras;
  bool get isInitialized => _isInitialized;
  String get errorMessage => _errorMessage;

  Future<bool> initialize() async {
    // Check if running on web
    if (kIsWeb) {
      _errorMessage = 'Camera is not supported on web platform. Please use mobile device.';
      print('Camera is not supported on web platform');
      return false;
    }

    try {
      // Request camera permission
      var status = await Permission.camera.request();
      if (status != PermissionStatus.granted) {
        _errorMessage = 'Camera permission denied';
        print('Camera permission denied');
        return false;
      }

      // Request microphone permission for audio
      var micStatus = await Permission.microphone.request();
      if (micStatus != PermissionStatus.granted) {
        _errorMessage = 'Microphone permission denied';
        print('Microphone permission denied');
        return false;
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        _errorMessage = 'No cameras available';
        print('No cameras available');
        return false;
      }

      // Initialize camera controller with back camera
      CameraDescription? backCamera;
      for (var camera in _cameras!) {
        if (camera.lensDirection == CameraLensDirection.back) {
          backCamera = camera;
          break;
        }
      }
      
      if (backCamera == null) {
        backCamera = _cameras![0]; // Use first camera if no back camera
      }

      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      _isInitialized = true;
      _errorMessage = '';
      return true;
    } catch (e) {
      _errorMessage = 'Error initializing camera: $e';
      print('Error initializing camera: $e');
      return false;
    }
  }

  Future<void> startStreaming(String rtmpUrl) async {
    if (!_isInitialized || _controller == null) {
      print('Camera not initialized');
      return;
    }

    try {
      // Start video recording (simulating RTMP streaming)
      await _controller!.startImageStream((image) {
        // Here you would typically send the image data to RTMP server
        // For demo purposes, we'll just print that streaming is active
        print('Streaming frame to RTMP server: $rtmpUrl');
      });
      
      print('Streaming started successfully');
    } catch (e) {
      print('Error starting stream: $e');
      rethrow;
    }
  }

  Future<void> stopStreaming() async {
    if (_controller != null) {
      try {
        await _controller!.stopImageStream();
        print('Streaming stopped');
      } catch (e) {
        print('Error stopping stream: $e');
        rethrow;
      }
    }
  }

  Future<void> takePicture() async {
    if (!_isInitialized || _controller == null) {
      print('Camera not initialized');
      return;
    }

    try {
      final image = await _controller!.takePicture();
      print('Picture taken: ${image.path}');
    } catch (e) {
      print('Error taking picture: $e');
      rethrow;
    }
  }

  void dispose() {
    _controller?.dispose();
    _isInitialized = false;
    _errorMessage = '';
  }

  // Check if running on web
  static bool get isWeb => kIsWeb;
}
