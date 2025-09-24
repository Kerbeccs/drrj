import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/passenger_view_model.dart';
import '../view_models/auth_view_model.dart';

class RideRequestWidget extends StatefulWidget {
  const RideRequestWidget({super.key});

  @override
  State<RideRequestWidget> createState() => _RideRequestWidgetState();
}

class _RideRequestWidgetState extends State<RideRequestWidget> {
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PassengerViewModel>(
      builder: (context, passengerViewModel, child) {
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
            padding: const EdgeInsets.all(16.0), // Reduced from 20
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Add this to prevent expansion
              children: [
                const Text(
                  'Book Your Ride',
                  style: TextStyle(
                    fontSize: 22, // Reduced from 24
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const SizedBox(height: 12), // Reduced from 16

                // Pickup Location
                _buildLocationField(
                  controller: _pickupController,
                  label: 'Pickup Location',
                  hint: 'Enter pickup location',
                  icon: Icons.location_on,
                  suggestions: passengerViewModel.pickupSuggestions,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      passengerViewModel.searchPickupLocations(value);
                    } else {
                      passengerViewModel.clearError();
                    }
                  },
                  onSuggestionSelected: (suggestion) {
                    passengerViewModel.setPickupLocation(suggestion);
                    _pickupController.text = suggestion['formattedAddress'];
                  },
                ),
                const SizedBox(height: 8), // Reduced from 12

                // Dropoff Location
                _buildLocationField(
                  controller: _dropoffController,
                  label: 'Dropoff Location',
                  hint: 'Enter dropoff location',
                  icon: Icons.location_on_outlined,
                  suggestions: passengerViewModel.dropoffSuggestions,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      passengerViewModel.searchDropoffLocations(value);
                    } else {
                      passengerViewModel.clearError();
                    }
                  },
                  onSuggestionSelected: (suggestion) {
                    passengerViewModel.setDropoffLocation(suggestion);
                    _dropoffController.text = suggestion['formattedAddress'];
                  },
                ),
                const SizedBox(height: 12), // Reduced from 16

                // Directions Button
                if (passengerViewModel.pickupLocation != null &&
                    passengerViewModel.dropoffLocation != null)
                  SizedBox(
                    width: double.infinity,
                    height: 45, // Reduced from 50
                    child: ElevatedButton.icon(
                      onPressed: passengerViewModel.isLoading
                          ? null
                          : () => passengerViewModel.getDirections(),
                      icon: const Icon(Icons.directions),
                      label: const Text('Get Directions'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12), // Reduced from 16

                // Directions Info
                if (passengerViewModel.directions != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Route Information',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4CAF50),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Distance: ${passengerViewModel.directions!['distance']}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        Text(
                          'Duration: ${passengerViewModel.directions!['duration']}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                // Debug Info (remove in production)
                if (passengerViewModel.pickupLocation != null ||
                    passengerViewModel.dropoffLocation != null) ...[
                  const SizedBox(height: 8), // Reduced from 12
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Debug Info:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          'Pickup: ${passengerViewModel.pickupLocation != null ? "SET" : "NULL"}',
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          'Dropoff: ${passengerViewModel.dropoffLocation != null ? "SET" : "NULL"}',
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          'Loading: ${passengerViewModel.isLoading ? "YES" : "NO"}',
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 8), // Reduced from 12

                // Temporary Test Button (remove after fixing API)
                Container(
                  padding: const EdgeInsets.all(6), // Reduced from 8
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '⚠️ TEMPORARY TEST (Google Places API not working):',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11, // Reduced from 12
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 6), // Reduced from 8
                      SizedBox(
                        width: double.infinity,
                        height: 35, // Reduced from 40
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              passengerViewModel.setTestLocations(),
                          icon: const Icon(Icons.bug_report,
                              size: 14), // Reduced from 16
                          label: const Text('Set Test Locations',
                              style:
                                  TextStyle(fontSize: 12)), // Reduced font size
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

                const SizedBox(height: 8), // Reduced from 12

                // Book Ride Button
                SizedBox(
                  width: double.infinity,
                  height: 45, // Reduced from 50
                  child: ElevatedButton.icon(
                    onPressed: (passengerViewModel.pickupLocation != null &&
                            passengerViewModel.dropoffLocation != null &&
                            !passengerViewModel.isLoading)
                        ? () => _bookRide(passengerViewModel)
                        : null,
                    icon: const Icon(Icons.local_taxi),
                    label: const Text('Book Ride'),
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
                if (passengerViewModel.errorMessage != null) ...[
                  const SizedBox(height: 12), // Reduced from 16
                  Container(
                    padding: const EdgeInsets.all(10), // Reduced from 12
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
                            passengerViewModel.errorMessage!,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: passengerViewModel.clearError,
                          color: Colors.red[600],
                        ),
                      ],
                    ),
                  ),
                ],

                // Add bottom padding to prevent overflow
                const SizedBox(height: 16), // Reduced from 20
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required List<Map<String, dynamic>> suggestions,
    required Function(String) onChanged,
    required Function(Map<String, dynamic>) onSuggestionSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1976D2),
          ),
        ),
        const SizedBox(height: 6), // Reduced from 8
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF1976D2)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12), // Reduced padding
          ),
          onChanged: onChanged,
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 6), // Reduced from 8
          Container(
            constraints:
                const BoxConstraints(maxHeight: 120), // Reduced from 150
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
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                final suggestion = suggestions[index];
                return ListTile(
                  dense: true, // Make tiles more compact
                  leading: const Icon(Icons.location_on,
                      color: Color(0xFF1976D2), size: 20), // Smaller icon
                  title: Text(
                    suggestion['name'] ?? '',
                    style: const TextStyle(fontSize: 14), // Smaller text
                  ),
                  subtitle: Text(
                    suggestion['formattedAddress'] ?? '',
                    style: const TextStyle(fontSize: 12), // Smaller text
                  ),
                  onTap: () => onSuggestionSelected(suggestion),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  void _bookRide(PassengerViewModel passengerViewModel) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final passengerPhone = authViewModel.currentUser?.phone ?? '';
    final userId = authViewModel.currentUser?.id;

    final success = await passengerViewModel.createRideRequest(
      passengerPhone,
      userId: userId,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride request created successfully!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );

      // Reset form
      passengerViewModel.resetForm();
      _pickupController.clear();
      _dropoffController.clear();
    }
  }
}
