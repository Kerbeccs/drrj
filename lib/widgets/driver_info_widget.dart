import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/driver_view_model.dart';
import '../view_models/auth_view_model.dart';

class DriverInfoWidget extends StatefulWidget {
  const DriverInfoWidget({super.key});

  @override
  State<DriverInfoWidget> createState() => _DriverInfoWidgetState();
}

class _DriverInfoWidgetState extends State<DriverInfoWidget> {
  final _carNumberController = TextEditingController();
  final _seatCountController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load any saved drafts when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final driverViewModel =
          Provider.of<DriverViewModel>(context, listen: false);
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);

      // Pre-populate car number from logged-in user
      final currentUser = authViewModel.currentUser;
      if (currentUser?.carNumber != null) {
        _carNumberController.text = currentUser!.carNumber!;
        driverViewModel.setCarNumber(currentUser.carNumber!);
      }

      driverViewModel.loadLocationDraft();
    });
  }

  @override
  void dispose() {
    _carNumberController.dispose();
    _seatCountController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DriverViewModel>(
      builder: (context, driverViewModel, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0), // Reduced from 16
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Add this to prevent expansion
              children: [
                const Text(
                  'Driver Information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const SizedBox(height: 8), // Reduced from 12

                // Car Number Field (from user profile)
                Consumer<AuthViewModel>(
                  builder: (context, authViewModel, child) {
                    final currentUser = authViewModel.currentUser;
                    return TextFormField(
                      controller: _carNumberController,
                      readOnly: currentUser?.carNumber != null,
                      decoration: InputDecoration(
                        labelText: 'Car Number',
                        hintText: currentUser?.carNumber != null
                            ? 'Car number from your profile'
                            : 'Enter your car number',
                        prefixIcon: const Icon(Icons.directions_car,
                            color: Color(0xFF1976D2)),
                        suffixIcon: currentUser?.carNumber != null
                            ? const Icon(Icons.lock,
                                color: Colors.grey, size: 20)
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: currentUser?.carNumber != null
                            ? Colors.grey[100]
                            : Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                      ),
                      style: TextStyle(
                        color: currentUser?.carNumber != null
                            ? Colors.grey[700]
                            : Colors.black,
                        fontWeight: currentUser?.carNumber != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      onChanged: currentUser?.carNumber == null
                          ? (value) => driverViewModel.setCarNumber(value)
                          : null,
                    );
                  },
                ),
                const SizedBox(height: 6), // Reduced from 8

                // Seat Count Field
                TextFormField(
                  controller: _seatCountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Number of Seats',
                    hintText: 'Enter number of seats',
                    prefixIcon: const Icon(Icons.airline_seat_recline_normal,
                        color: Color(0xFF1976D2)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8), // Reduced vertical padding
                  ),
                  onChanged: (value) {
                    final seatCount = int.tryParse(value) ?? 0;
                    driverViewModel.setSeatCount(seatCount);
                  },
                ),
                const SizedBox(height: 8), // Reduced from 12

                // Location Search Section
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: Color(0xFF1976D2)),
                          SizedBox(width: 8),
                          Text(
                            'Current Location',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1976D2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Location Search Field
                      _buildLocationSearchField(driverViewModel),

                      const SizedBox(height: 6),

                      // Current Location Display
                      if (driverViewModel.currentLocation != null) ...[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.check_circle,
                                      color: Color(0xFF4CAF50), size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    'Location Set ✓',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      color: Color(0xFF4CAF50),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Latitude: ${driverViewModel.currentLocation!['lat']?.toStringAsFixed(6)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                'Longitude: ${driverViewModel.currentLocation!['lng']?.toStringAsFixed(6)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Location saved as draft',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF4CAF50),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange[200]!),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.location_off,
                                  color: Colors.orange, size: 16),
                              SizedBox(width: 4),
                              Text(
                                'No location set - Search above or use GPS',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 6),

                      // Location Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: driverViewModel.isLoading
                                  ? null
                                  : () async {
                                      await driverViewModel
                                          .getCurrentLocation();
                                      if (driverViewModel.currentLocation !=
                                          null) {
                                        _showLocationSuccess();
                                      } else if (driverViewModel.errorMessage !=
                                              null &&
                                          driverViewModel.errorMessage!
                                              .contains('permission')) {
                                        _showPermissionGuidance();
                                      }
                                    },
                              icon: driverViewModel.isLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : const Icon(Icons.my_location),
                              label: Text(driverViewModel.isLoading
                                  ? 'Getting GPS...'
                                  : 'Use GPS'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4CAF50),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: driverViewModel.isLocationTracking
                                  ? () => driverViewModel.stopLocationTracking()
                                  : (driverViewModel.currentLocation != null
                                      ? () => _startLocationTracking(
                                          driverViewModel)
                                      : null),
                              icon: Icon(
                                driverViewModel.isLocationTracking
                                    ? Icons.stop
                                    : Icons.play_arrow,
                              ),
                              label: Text(
                                driverViewModel.isLocationTracking
                                    ? 'Stop Tracking'
                                    : 'Start Tracking',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    driverViewModel.isLocationTracking
                                        ? Colors.red
                                        : const Color(0xFF1976D2),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Test Location Button (for debugging)
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 35,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Set a test location
                            driverViewModel.setLocationFromSearch({
                              'geometry': {
                                'lat': 40.7128,
                                'lng': -74.0060,
                              },
                              'formattedAddress': 'New York, NY, USA',
                            });
                            _showLocationSuccess();
                          },
                          icon: const Icon(Icons.bug_report, size: 14),
                          label: const Text('Test Location (NYC)',
                              style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Save Details Button
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton.icon(
                    onPressed: (driverViewModel.carNumber.isNotEmpty &&
                            driverViewModel.seatCount > 0 &&
                            driverViewModel.currentLocation != null &&
                            !driverViewModel.isLoading)
                        ? () => _saveDriverDetails(driverViewModel)
                        : null,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Driver Details'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                // Error Message
                if (driverViewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[600]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            driverViewModel.errorMessage!,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: driverViewModel.clearError,
                          color: Colors.red[600],
                        ),
                      ],
                    ),
                  ),
                ],

                // Add bottom padding to prevent overflow
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocationSearchField(DriverViewModel driverViewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Search Location:',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1976D2),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _locationController,
          decoration: InputDecoration(
            hintText: 'Search for your current location (e.g., "Central Park")',
            prefixIcon: const Icon(Icons.search, color: Color(0xFF1976D2)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          onChanged: (value) {
            if (value.isNotEmpty) {
              driverViewModel.searchLocation(value);
            } else {
              driverViewModel.clearError();
            }
          },
        ),

        // Location Suggestions
        if (driverViewModel.locationSuggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 120),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: driverViewModel.locationSuggestions.length,
              itemBuilder: (context, index) {
                final suggestion = driverViewModel.locationSuggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on,
                      color: Color(0xFF1976D2), size: 18),
                  title: Text(
                    suggestion['name'] ?? '',
                    style: const TextStyle(fontSize: 13),
                  ),
                  subtitle: Text(
                    suggestion['formattedAddress'] ?? '',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onTap: () {
                    driverViewModel.setLocationFromSearch(suggestion);
                    _locationController.text =
                        suggestion['formattedAddress'] ?? '';
                    _showLocationSuccess();
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  void _saveDriverDetails(DriverViewModel driverViewModel) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final driverId = authViewModel.currentUser?.id ?? '';

    final success = await driverViewModel.saveDriverDetails(driverId);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Driver details saved successfully!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  void _startLocationTracking(DriverViewModel driverViewModel) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final driverId = authViewModel.currentUser?.id ?? '';

    await driverViewModel.startLocationTracking(driverId);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location tracking started!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  // Show success message when location is set
  void _showLocationSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Location set successfully! ✓'),
        backgroundColor: Color(0xFF4CAF50),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Show permission guidance dialog
  void _showPermissionGuidance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'This app needs location access to work properly. '
          'Please go to your device Settings > Apps > DRRJ Ride App > Permissions '
          'and enable Location access.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
