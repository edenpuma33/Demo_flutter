# Flutter Demo Mobile App

A Flutter mobile application demonstrating two main features:
1. **Add POI (Points of Interest)** - Add location data to database via API
2. **Live Stream** - Broadcast video to RTMP server

## Features

### 1. Add POI Feature
- 📍 **GPS Location Services**: Get current location using device GPS
- 🗺️ **Interactive Map Display**: Show location on OpenStreetMap
- 📝 **Form Input**: Project ID, POI Name, and optional Properties
- 🌐 **API Integration**: Send data to database via HTTP API
- 📊 **GeoJSON Format**: Store location data in GeoJSON Point format

### 2. Live Stream Feature
- 📹 **Camera Integration**: Access device camera for video capture
- 🎥 **RTMP Streaming**: Broadcast video to RTMP server
- 🎤 **Audio Support**: Include microphone audio in stream
- ⏯️ **Stream Controls**: Start/Stop streaming with status indicators
- 🔧 **Camera Management**: Initialize and manage camera resources

## Tech Stack

- **Framework**: Flutter 3.4.4+
- **Language**: Dart
- **Dependencies**:
  - `geolocator` - GPS location services
  - `camera` - Camera access and video capture
  - `flutter_map` - Interactive map display
  - `http` - API communication
  - `permission_handler` - Device permissions

## Setup Instructions

### Prerequisites
- Flutter SDK 3.4.4 or higher
- Android Studio / VS Code
- Android device/emulator or iOS device/simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd flutter_application
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate model files**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Configuration

#### API Configuration
Update the API base URL in `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'https://your-api-server.com/api';
```

#### RTMP Server Configuration
Update the RTMP URL in `lib/screens/live_stream_screen.dart`:
```dart
text: 'rtmp://your-rtmp-server.com/live/stream-key'
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── poi.dart             # POI data model
├── screens/
│   ├── poi_screen.dart      # POI creation screen
│   └── live_stream_screen.dart # Live streaming screen
└── services/
    ├── api_service.dart     # API communication
    ├── camera_service.dart  # Camera management
    └── location_service.dart # GPS location services
```

## Database Schema

### POI Data Structure
```json
{
  "id": "optional-uuid",
  "projectId": "string",
  "name": "string",
  "properties": {
    "description": "string",
    "other_fields": "value"
  },
  "geometry": {
    "type": "Point",
    "coordinates": [longitude, latitude]
  }
}
```

## Permissions

### Android Permissions
- `ACCESS_FINE_LOCATION` - GPS location access
- `ACCESS_COARSE_LOCATION` - Network-based location
- `CAMERA` - Camera access
- `RECORD_AUDIO` - Microphone access
- `INTERNET` - Network access

### iOS Permissions
- `NSCameraUsageDescription` - Camera usage description
- `NSMicrophoneUsageDescription` - Microphone usage description
- `NSLocationWhenInUseUsageDescription` - Location usage description

## Demo Usage

### Adding a POI
1. Open the app and tap "Add POI"
2. Wait for GPS location to be acquired
3. Fill in Project ID and POI Name
4. Optionally add Properties (JSON format)
5. Tap "Add POI to Database"

### Live Streaming
1. Open the app and tap "Live Stream"
2. Grant camera and microphone permissions
3. Enter RTMP server URL
4. Tap "Start Stream" to begin broadcasting
5. Tap "Stop Stream" to end broadcasting

## Development Notes

### Demo Mode
- Location services are simulated for demo purposes
- Camera streaming shows preview but doesn't actually connect to RTMP server
- API calls are logged but may not reach actual server

### Production Considerations
- Implement proper error handling
- Add authentication for API calls
- Use real RTMP streaming library (e.g., `flutter_rtmp_publisher`)
- Add proper validation and security measures
- Implement offline storage and sync

## Troubleshooting

### Common Issues
1. **Location not working**: Check GPS permissions and device location settings
2. **Camera not initializing**: Verify camera permissions are granted
3. **API calls failing**: Check internet connection and API server status
4. **Build errors**: Run `flutter clean` and `flutter pub get`

### Debug Mode
Enable debug logging by checking console output for detailed error messages.

## License

This project is for demonstration purposes only.
