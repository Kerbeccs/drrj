import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/map_view_model.dart';
import '../services/firebase_service.dart';
import '../views/map_screen.dart';

class PassengerRideStatusWidget extends StatefulWidget {
  const PassengerRideStatusWidget({super.key});

  @override
  State<PassengerRideStatusWidget> createState() =>
      _PassengerRideStatusWidgetState();
}

class _PassengerRideStatusWidgetState extends State<PassengerRideStatusWidget> {
  final FirebaseService _firebaseService = FirebaseService();
  String? _lastRideRequestId;

  @override
  void initState() {
    super.initState();
    _checkForPassengerRide();
  }

  void _checkForPassengerRide() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final currentUser = authViewModel.currentUser;

    print('🔍 Checking passenger ride for user: ${currentUser?.phone}');

    if (currentUser != null) {
      // Get the passenger's most recent allocated ride request
      final rideRequests =
          await _firebaseService.getPassengerRideRequests(currentUser.phone);

      print(
          '📋 Found ${rideRequests.length} ride requests for ${currentUser.phone}');

      final allocatedRide =
          rideRequests.where((ride) => ride.status == 'allocated').firstOrNull;

      print(
          '🎯 Allocated ride found: ${allocatedRide?.id} with status: ${allocatedRide?.status}');

      if (allocatedRide != null && _lastRideRequestId != allocatedRide.id) {
        _lastRideRequestId = allocatedRide.id;
        print('🗺️ Loading passenger ride: ${allocatedRide.id}');
        if (mounted) {
          final mapViewModel =
              Provider.of<MapViewModel>(context, listen: false);
          await mapViewModel.loadPassengerRide(allocatedRide.id);
          print('✅ Map view model loaded for passenger ride');
        }
      } else {
        print('❌ No new allocated ride found or same ride as before');
      }
    } else {
      print('❌ No current user found');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MapViewModel>(
      builder: (context, mapViewModel, child) {
        // Don't show widget if no ride data or if it's loading/error on first load
        if (mapViewModel.currentRide == null && !mapViewModel.isLoading) {
          return const SizedBox.shrink();
        }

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
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your Ride Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                    IconButton(
                      onPressed: _checkForPassengerRide,
                      icon: const Icon(
                        Icons.refresh,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Content based on state
                if (mapViewModel.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (mapViewModel.errorMessage != null)
                  _buildErrorOrNoRideState(mapViewModel.errorMessage!)
                else if (mapViewModel.currentRide == null)
                  const SizedBox.shrink()
                else
                  _buildRideStatusContent(mapViewModel),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorOrNoRideState(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.orange.shade700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideStatusContent(MapViewModel mapViewModel) {
    final ride = mapViewModel.currentRide!;
    final currentUser =
        Provider.of<AuthViewModel>(context, listen: false).currentUser;
    final userRide =
        mapViewModel.getRideRequestByPhone(currentUser?.phone ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status indicator
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade600),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ride Allocated!',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Driver assigned and route optimized',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Driver info
        _buildInfoRow(
          icon: Icons.person,
          iconColor: Colors.blue,
          title: 'Driver',
          subtitle: ride.allocatedDriver,
        ),
        const SizedBox(height: 12),

        // Your destination
        if (userRide != null) ...[
          _buildInfoRow(
            icon: Icons.location_on,
            iconColor: Colors.red,
            title: 'Your Destination',
            subtitle: userRide.dropoff['name'] ?? 'Destination',
          ),
          const SizedBox(height: 12),
        ],

        // Shared ride info
        if (mapViewModel.rideRequests.length > 1) ...[
          _buildInfoRow(
            icon: Icons.group,
            iconColor: Colors.purple,
            title: 'Shared Ride',
            subtitle: '${mapViewModel.rideRequests.length} passengers total',
          ),
          const SizedBox(height: 16),
        ] else ...[
          const SizedBox(height: 16),
        ],

        // View route button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => MapScreen(
                    ridesData: ride,
                    userType: 'passenger',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.map),
            label: const Text('View Route Map'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1976D2),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
