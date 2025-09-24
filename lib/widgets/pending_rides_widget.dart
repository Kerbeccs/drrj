import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/driver_view_model.dart';
import '../view_models/auth_view_model.dart';
import '../models/ride_request_model.dart';

class PendingRidesWidget extends StatefulWidget {
  const PendingRidesWidget({super.key});

  @override
  State<PendingRidesWidget> createState() => _PendingRidesWidgetState();
}

class _PendingRidesWidgetState extends State<PendingRidesWidget> {
  @override
  Widget build(BuildContext context) {
    return Consumer<DriverViewModel>(
      builder: (context, driverViewModel, child) {
        return Container(
          padding: const EdgeInsets.all(16.0), // Reduced from 20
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // Add this to prevent expansion
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pending Ride Requests',
                    style: TextStyle(
                      fontSize: 18, // Reduced from 20
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Temporarily disabled due to Firestore index issue
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Pending rides feature temporarily disabled'),
                          backgroundColor: Colors.orange,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh, color: Colors.grey),
                    tooltip: 'Refresh (Temporarily Disabled)',
                  ),
                ],
              ),
              const SizedBox(height: 16), // Reduced from 20

              if (driverViewModel.isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF1976D2),
                  ),
                )
              else if (driverViewModel.pendingRides.isEmpty)
                Container(
                  padding: const EdgeInsets.all(30), // Reduced from 40
                  child: const Column(
                    children: [
                      Icon(
                        Icons.engineering,
                        size: 48, // Reduced from 64
                        color: Colors.orange,
                      ),
                      SizedBox(height: 12), // Reduced from 16
                      Text(
                        'Pending Rides Temporarily Disabled',
                        style: TextStyle(
                          fontSize: 16, // Reduced from 18
                          color: Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 6), // Reduced from 8
                      Text(
                        'Firestore index configuration needed.\nThis feature will be available soon.',
                        style: TextStyle(
                          fontSize: 13, // Reduced from 14
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 300, // Fixed height instead of Expanded
                  child: ListView.builder(
                    shrinkWrap: true, // Add this
                    itemCount: driverViewModel.pendingRides.length,
                    itemBuilder: (context, index) {
                      final ride = driverViewModel.pendingRides[index];
                      return _buildRideCard(ride, driverViewModel);
                    },
                  ),
                ),

              // Error Message
              if (driverViewModel.errorMessage != null) ...[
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
              const SizedBox(height: 12), // Reduced from 16
            ],
          ),
        );
      },
    );
  }

  Widget _buildRideCard(
      RideRequestModel ride, DriverViewModel driverViewModel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.person, color: Color(0xFF1976D2)),
                  const SizedBox(width: 8),
                  Text(
                    'Passenger: ${ride.passengerPhone}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Pending',
                  style: TextStyle(
                    color: Colors.orange[800],
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Pickup Location
          _buildLocationRow(
            icon: Icons.location_on,
            label: 'Pickup',
            location: ride.pickup,
            color: Colors.green,
          ),
          const SizedBox(height: 12),

          // Dropoff Location
          _buildLocationRow(
            icon: Icons.location_on_outlined,
            label: 'Dropoff',
            location: ride.dropoff,
            color: Colors.red,
          ),
          const SizedBox(height: 16),

          // Time
          Row(
            children: [
              const Icon(Icons.access_time, color: Colors.grey, size: 16),
              const SizedBox(width: 8),
              Text(
                'Requested: ${_formatDateTime(ride.createdAt)}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: driverViewModel.isLoading
                      ? null
                      : () => _acceptRide(ride, driverViewModel),
                  icon: const Icon(Icons.check),
                  label: const Text('Accept Ride'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _viewDetails(ride),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('View Details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1976D2),
                    side: const BorderSide(color: Color(0xFF1976D2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow({
    required IconData icon,
    required String label,
    required Map<String, dynamic> location,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                location['formattedAddress'] ?? 'Location not specified',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  void _acceptRide(
      RideRequestModel ride, DriverViewModel driverViewModel) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final driverId = authViewModel.currentUser?.id ?? '';
    final driverPhone = authViewModel.currentUser?.phone ?? '';

    final success =
        await driverViewModel.acceptRide(ride.id, driverId, driverPhone);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride accepted successfully!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  void _viewDetails(RideRequestModel ride) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ride Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Passenger: ${ride.passengerPhone}'),
            const SizedBox(height: 8),
            Text('Pickup: ${ride.pickup['formattedAddress'] ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Dropoff: ${ride.dropoff['formattedAddress'] ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Status: ${ride.status}'),
            const SizedBox(height: 8),
            Text('Created: ${_formatDateTime(ride.createdAt)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
