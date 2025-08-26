import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/camera_service.dart';

class LiveStreamScreen extends StatefulWidget {
  const LiveStreamScreen({super.key});

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  final CameraService _cameraService = CameraService();
  final _rtmpUrlController = TextEditingController(
    text: 'rtmp://your-rtmp-server.com/live/stream-key', // Demo RTMP URL
  );
  
  bool _isInitialized = false;
  bool _isStreaming = false;
  bool _isInitializing = false;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _isInitializing = true;
      _statusMessage = CameraService.isWeb 
        ? 'กล้องไม่รองรับบนเว็บ กรุณาใช้มือถือ'
        : 'กำลังเริ่มต้นกล้อง...';
    });

    try {
      final success = await _cameraService.initialize();
      setState(() {
        _isInitialized = success;
        _isInitializing = false;
        _statusMessage = success ? 'กล้องพร้อมใช้งาน' : _cameraService.errorMessage;
      });
      
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize camera: ${_cameraService.errorMessage}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _statusMessage = 'เกิดข้อผิดพลาด: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error initializing camera: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _startStreaming() async {
    if (!_isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera not initialized'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_rtmpUrlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter RTMP URL'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isStreaming = true;
      _statusMessage = 'กำลังเริ่มสตรีมมิ่ง...';
    });

    try {
      await _cameraService.startStreaming(_rtmpUrlController.text);
      setState(() {
        _statusMessage = 'กำลังสตรีมมิ่งไปยัง: ${_rtmpUrlController.text}';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Streaming started!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isStreaming = false;
        _statusMessage = 'เกิดข้อผิดพลาดในการสตรีมมิ่ง: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error starting stream: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopStreaming() async {
    try {
      await _cameraService.stopStreaming();
      setState(() {
        _isStreaming = false;
        _statusMessage = 'หยุดสตรีมมิ่งแล้ว';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Streaming stopped'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error stopping stream: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _takePicture() async {
    if (!_isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera not initialized'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await _cameraService.takePicture();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Picture taken successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error taking picture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Stream'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Platform Warning (for web)
            if (CameraService.isWeb)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[300]!),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'เว็บแพลตฟอร์ม: กล้องไม่รองรับ กรุณาใช้มือถือเพื่อการสตรีมมิ่ง',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            // Camera Preview
            Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _isInitialized && _cameraService.controller != null
                  ? CameraPreview(_cameraService.controller!)
                  : Center(
                      child: _isInitializing
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('กำลังเริ่มต้นกล้อง...'),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                CameraService.isWeb ? Icons.camera_alt_outlined : Icons.camera_alt,
                                size: 64,
                                color: CameraService.isWeb ? Colors.red : Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                CameraService.isWeb ? 'กล้องไม่รองรับบนเว็บ' : 'กล้องไม่พร้อมใช้งาน',
                                style: TextStyle(
                                  color: CameraService.isWeb ? Colors.red : Colors.grey,
                                ),
                              ),
                              if (_cameraService.errorMessage.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _cameraService.errorMessage,
                                  style: const TextStyle(fontSize: 12, color: Colors.red),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                    ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Status Message
            if (_statusMessage.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CameraService.isWeb ? Colors.red[50] : Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: CameraService.isWeb ? Colors.red[200]! : Colors.blue[200]!),
                ),
                child: Text(
                  _statusMessage,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            
            const SizedBox(height: 16),
            
            // RTMP URL Input
            TextField(
              controller: _rtmpUrlController,
              decoration: const InputDecoration(
                labelText: 'RTMP Server URL',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
                hintText: 'rtmp://server.com/live/stream-key',
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Control Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (CameraService.isWeb || !_isInitialized || _isStreaming) ? null : _startStreaming,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Stream'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isStreaming ? _stopStreaming : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop Stream'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (CameraService.isWeb || !_isInitialized) ? null : _takePicture,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Status Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Stream Status',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        CameraService.isWeb ? Icons.error : (_isInitialized ? Icons.check_circle : Icons.error),
                        color: CameraService.isWeb ? Colors.red : (_isInitialized ? Colors.green : Colors.red),
                      ),
                      const SizedBox(width: 8),
                      Text('Camera: ${CameraService.isWeb ? "Not Supported" : (_isInitialized ? "Ready" : "Not Ready")}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        _isStreaming ? Icons.broadcast_on_personal : Icons.broadcast_on_personal_outlined,
                        color: _isStreaming ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text('Stream: ${_isStreaming ? "Live" : "Offline"}'),
                    ],
                  ),
                  if (_isStreaming) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cameraService.dispose();
    _rtmpUrlController.dispose();
    super.dispose();
  }
}
