import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'screens/poi_screen.dart';
import 'screens/live_stream_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Demo App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Mobile App Demo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Platform Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: kIsWeb ? Colors.orange[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kIsWeb ? Colors.orange[300]! : Colors.green[300]!),
              ),
              child: Row(
                children: [
                  Icon(
                    kIsWeb ? Icons.computer : Icons.phone_android,
                    color: kIsWeb ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      kIsWeb 
                        ? 'แพลตฟอร์ม: เว็บ (Web Platform)\nฟีเจอร์บางอย่างอาจทำงานได้จำกัด'
                        : 'แพลตฟอร์ม: มือถือ (Mobile Platform)\nฟีเจอร์ทั้งหมดพร้อมใช้งาน',
                      style: TextStyle(
                        fontSize: 12,
                        color: kIsWeb ? Colors.orange[800] : Colors.green[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // POI Feature Card
            Card(
              elevation: 4,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const POIScreen()),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 64,
                        color: kIsWeb ? Colors.orange : Colors.blue,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Add POI',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kIsWeb 
                          ? 'Add Points of Interest with simulated location (web demo)'
                          : 'Add Points of Interest with current GPS location',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Live Stream Feature Card
            Card(
              elevation: 4,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LiveStreamScreen()),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.videocam,
                        size: 64,
                        color: kIsWeb ? Colors.red : Colors.red,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Live Stream',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kIsWeb 
                          ? 'Camera not supported on web (mobile only)'
                          : 'Broadcast video to RTMP server',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Demo Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                children: [
                  const Text(
                    'Demo Features:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '• GPS Location Services\n'
                    '• Interactive Map Display\n'
                    '• Camera Integration\n'
                    '• RTMP Streaming\n'
                    '• API Database Integration',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kIsWeb 
                      ? '⚠️ Web Platform: Some features are limited'
                      : '✅ Mobile Platform: All features available',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: kIsWeb ? Colors.orange[800] : Colors.green[800],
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
}
