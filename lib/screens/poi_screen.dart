import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/poi.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

class POIScreen extends StatefulWidget {
  const POIScreen({super.key});

  @override
  State<POIScreen> createState() => _POIScreenState();
}

class _POIScreenState extends State<POIScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _projectIdController = TextEditingController();
  final _propertiesController = TextEditingController();
  
  LatLng? _currentLocation;
  bool _isLoading = false;
  bool _isGettingLocation = false;
  String _locationStatus = '';

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
      _locationStatus = LocationService.isWeb 
        ? 'กำลังใช้ตำแหน่งจำลองสำหรับเว็บ...'
        : 'กำลังดึงตำแหน่งปัจจุบัน...';
    });

    try {
      // Get real GPS location
      final position = await LocationService.getCurrentLocation();
      
      if (position != null) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _isGettingLocation = false;
          _locationStatus = LocationService.isWeb
            ? 'ตำแหน่งจำลอง (เว็บ): ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}\nกรุณาใช้มือถือเพื่อตำแหน่งจริง'
            : 'ตำแหน่งปัจจุบัน: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
        });
        
        // Get address from coordinates (only for mobile)
        if (!LocationService.isWeb) {
          final address = await LocationService.getAddressFromCoordinates(
            position.latitude, 
            position.longitude
          );
          if (address != null) {
            setState(() {
              _locationStatus += '\nที่อยู่: $address';
            });
          }
        }
      } else {
        // Try to get last known position as fallback (mobile only)
        if (!LocationService.isWeb) {
          final lastPosition = await LocationService.getLastKnownPosition();
          if (lastPosition != null) {
            setState(() {
              _currentLocation = LatLng(lastPosition.latitude, lastPosition.longitude);
              _isGettingLocation = false;
              _locationStatus = 'ตำแหน่งล่าสุด: ${lastPosition.latitude.toStringAsFixed(6)}, ${lastPosition.longitude.toStringAsFixed(6)}';
            });
          } else {
            setState(() {
              _isGettingLocation = false;
              _locationStatus = 'ไม่สามารถดึงตำแหน่งได้ กรุณาตรวจสอบการตั้งค่า GPS';
            });
          }
        } else {
          setState(() {
            _isGettingLocation = false;
            _locationStatus = 'ไม่สามารถดึงตำแหน่งได้บนเว็บ กรุณาใช้มือถือ';
          });
        }
      }
    } catch (e) {
      setState(() {
        _isGettingLocation = false;
        _locationStatus = 'เกิดข้อผิดพลาด: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
    }
  }

  Future<void> _addPOI() async {
    if (!_formKey.currentState!.validate() || _currentLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields and get location')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final poi = POI(
        projectId: _projectIdController.text,
        name: _nameController.text,
        properties: _propertiesController.text.isNotEmpty 
          ? {'description': _propertiesController.text}
          : null,
        geometry: GeoJSONPoint(
          coordinates: [_currentLocation!.longitude, _currentLocation!.latitude],
        ),
      );

      final success = await ApiService.addPOI(poi);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('POI added successfully!')),
        );
        _formKey.currentState!.reset();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add POI')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add POI'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Platform Warning (for web)
              if (LocationService.isWeb)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[300]!),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'เว็บแพลตฟอร์ม: ใช้ตำแหน่งจำลอง กรุณาใช้มือถือเพื่อตำแหน่งจริง',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

              // Map Section
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _currentLocation != null
                    ? FlutterMap(
                        options: MapOptions(
                          initialCenter: _currentLocation!,
                          initialZoom: 15,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.flutter_application',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _currentLocation!,
                                width: 80,
                                height: 80,
                                child: Icon(
                                  Icons.location_on,
                                  color: LocationService.isWeb ? Colors.orange : Colors.red,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Center(
                        child: _isGettingLocation
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 8),
                                Text('กำลังดึงตำแหน่ง...'),
                              ],
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.location_off, size: 48, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('ไม่มีตำแหน่ง'),
                              ],
                            ),
                      ),
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Location Status
              if (_locationStatus.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: LocationService.isWeb ? Colors.orange[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: LocationService.isWeb ? Colors.orange[200]! : Colors.blue[200]!),
                  ),
                  child: Text(
                    _locationStatus,
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              
              const SizedBox(height: 16),
              
              // Location Button
              ElevatedButton.icon(
                onPressed: _isGettingLocation ? null : _getCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: Text(_isGettingLocation ? 'กำลังดึงตำแหน่ง...' : 'ดึงตำแหน่งปัจจุบัน'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LocationService.isWeb ? Colors.orange : Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Form Fields
              TextFormField(
                controller: _projectIdController,
                decoration: const InputDecoration(
                  labelText: 'Project ID *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter Project ID';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'POI Name *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.place),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter POI Name';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _propertiesController,
                decoration: const InputDecoration(
                  labelText: 'Properties (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  hintText: 'Enter additional properties as JSON',
                ),
                maxLines: 3,
              ),
              
              const SizedBox(height: 24),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _addPOI,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Add POI to Database'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _projectIdController.dispose();
    _propertiesController.dispose();
    super.dispose();
  }
}
