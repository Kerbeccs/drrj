# DRRJ Ride App

A Flutter-based ride-sharing application built with MVVM architecture, Firebase backend, and Google Maps integration.

## Features

- **User Authentication**: Login system with hardcoded credentials for demo purposes
- **Passenger Dashboard**: Book rides with pickup and dropoff location selection
- **Driver Dashboard**: Accept ride requests and track location
- **Google Maps Integration**: Location search, directions, and real-time tracking
- **Firebase Backend**: Cloud Firestore for data storage and real-time updates

## Demo Credentials

- **Passenger**: Phone: `1234567890`, Password: `cou001`
- **Driver**: Phone: `0987654321`, Password: `dri001`

## Project Structure (MVVM Architecture)

```
lib/
├── config/
│   └── firebase_config.dart          # Firebase configuration
├── models/
│   ├── user_model.dart               # User data model
│   └── ride_request_model.dart       # Ride request data model
├── services/
│   ├── firebase_service.dart         # Firebase operations
│   └── google_maps_service.dart      # Google Maps API operations
├── view_models/
│   ├── auth_view_model.dart          # Authentication logic
│   ├── passenger_view_model.dart     # Passenger operations logic
│   └── driver_view_model.dart        # Driver operations logic
├── views/
│   ├── login_screen.dart             # Login screen
│   ├── passenger_dashboard.dart      # Passenger main screen
│   └── driver_dashboard.dart         # Driver main screen
├── widgets/
│   ├── ride_request_widget.dart      # Passenger ride booking widget
│   ├── driver_info_widget.dart       # Driver information widget
│   └── pending_rides_widget.dart     # Pending rides list widget
└── main.dart                         # App entry point
```

## Prerequisites

- Flutter SDK (3.5.4 or higher)
- Dart SDK
- Android Studio / VS Code
- Firebase project
- Google Maps API key

## Setup Instructions

### 1. Clone and Install Dependencies

```bash
git clone <repository-url>
cd drrj
flutter pub get
```

### 2. Firebase Setup

1. **Create Firebase Project**:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project or use existing one

2. **Enable Services**:
   - **Cloud Firestore**: Enable and create database
   - **Authentication**: Enable (optional for now, using hardcoded auth)

3. **Android App Configuration**:
   - Add Android app to Firebase project
   - Package name: `com.drrj.rideapp` (or your preferred name)
   - Download `google-services.json`
   - Place it in `android/app/` directory

4. **Firestore Security Rules**:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /{document=**} {
         allow read, write: if false;
       }
       match /drivers/{driverId} {
         allow read, write: if request.time < timestamp.date(2099, 1, 1);
       }
       match /rideRequests/{rideId} {
         allow read, write: if request.time < timestamp.date(2099, 1, 1);
       }
     }
   }
   ```

### 3. Google Maps Setup

1. **Enable APIs**:
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Enable these APIs:
     - Maps SDK for Android
     - Places API
     - Directions API
     - Geocoding API
     - Distance Matrix API

2. **API Key**:
   - Create API key
   - Restrict to Android apps with your package name
   - The API key is already configured in `google_maps_service.dart`

### 4. Android Configuration

1. **Permissions** (already in `android/app/src/main/AndroidManifest.xml`):
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   ```

2. **Google Services Plugin** (already in `android/build.gradle`):
   ```gradle
   classpath 'com.google.gms:google-services:4.4.3'
   ```

3. **App-level Gradle** (already in `android/app/build.gradle`):
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

### 5. Run the App

```bash
flutter run
```

## Usage

### Passenger Flow
1. Login with passenger credentials
2. Enter pickup and dropoff locations
3. Get directions and route information
4. Book the ride

### Driver Flow
1. Login with driver credentials
2. Enter car number and seat count
3. Get current location
4. Start location tracking
5. View and accept pending ride requests

## Data Models

### User Model
- `id`: Unique identifier
- `phone`: Phone number
- `userType`: 'passenger' or 'driver'
- `carNumber`: Driver's car number (optional)
- `seatCount`: Number of seats (optional)
- `location`: Current location coordinates
- `createdAt`, `updatedAt`: Timestamps

### Ride Request Model
- `id`: Unique identifier
- `passengerPhone`: Passenger's phone number
- `pickup`: Pickup location details
- `dropoff`: Dropoff location details
- `status`: Request status
- `driverId`, `driverPhone`: Driver details (when accepted)
- `createdAt`, `updatedAt`: Timestamps

## Firebase Collections

- **`drivers`**: Driver information and location
- **`rideRequests`**: Ride booking requests

## API Integration

- **Google Places API**: Location search and autocomplete
- **Google Directions API**: Route calculation
- **Google Geocoding API**: Address to coordinates conversion
- **Google Distance Matrix API**: Distance and duration calculation

## Security Notes

- Current implementation uses hardcoded authentication for demo
- Firestore rules are permissive for development
- API keys are exposed in code (should be secured in production)
- Location permissions are required for full functionality

## Troubleshooting

### Common Issues

1. **Firebase not initialized**:
   - Ensure `google-services.json` is in `android/app/`
   - Check Firebase project configuration

2. **Location not working**:
   - Grant location permissions
   - Enable location services on device

3. **Google Maps not loading**:
   - Verify API key is correct
   - Check API restrictions and quotas

4. **Build errors**:
   - Run `flutter clean` and `flutter pub get`
   - Check Flutter and Dart versions

### Debug Mode

The app includes comprehensive error handling and logging. Check the console for detailed error messages during development.

## Future Enhancements

- Real-time chat between passenger and driver
- Payment integration
- Push notifications
- Route optimization
- Driver rating system
- Ride history
- Emergency contacts
- Multi-language support

## Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## License

This project is for educational and demonstration purposes.

## Support

For issues and questions, please check the troubleshooting section or create an issue in the repository.

# every time location changes were done or something related to location was done AndroidManifes.xml file was changed