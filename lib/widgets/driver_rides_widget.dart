import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/map_view_model.dart';
import '../views/map_screen.dart';

class DriverRidesWidget extends StatefulWidget {
  const DriverRidesWidget({super.key});

  @override
  State<DriverRidesWidget> createState() => _DriverRidesWidgetState();
}

class _DriverRidesWidgetState extends State<DriverRidesWidget> {
  @override
  void initState() {
    super.initState();
    _loadDriverRides();
  }

  void _loadDriverRides() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      final mapViewModel = Provider.of<MapViewModel>(context, listen: false);
      final currentUser = authViewModel.currentUser;

      if (currentUser != null) {
        mapViewModel.loadDriverRides(currentUser.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MapViewModel>(
      builder: (context, mapViewModel, child) {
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
                      'Assigned Rides',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                    IconButton(
                      onPressed: _loadDriverRides,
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
                  _buildErrorState(mapViewModel.errorMessage!)
                else if (mapViewModel.currentRide == null)
                  _buildNoRidesState()
                else
                  _buildRidesContent(mapViewModel),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoRidesState() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: const Column(
        children: [
          Icon(
            Icons.directions_car_outlined,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'No rides assigned',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'You will see your assigned rides here once allocated',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRidesContent(MapViewModel mapViewModel) {
    final ride = mapViewModel.currentRide!;
    final rideRequests = mapViewModel.rideRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status and summary
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1976D2).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFF1976D2),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status: ${ride.status.toUpperCase()}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                    Text(
                      '${rideRequests.length} passenger(s) assigned',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Start location
        _buildLocationRow(
          icon: Icons.my_location,
          iconColor: Colors.green,
          title: 'Start Location',
          subtitle:
              '${ride.startLatitude.toStringAsFixed(4)}, ${ride.startLongitude.toStringAsFixed(4)}',
        ),
        const SizedBox(height: 12),

        // Passengers list
        if (rideRequests.isNotEmpty) ...[
          const Text(
            'Passengers:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1976D2),
            ),
          ),
          const SizedBox(height: 8),
          ...rideRequests.take(3).map((request) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildLocationRow(
                  icon: Icons.person,
                  iconColor: Colors.blue,
                  title: request.passengerPhone,
                  subtitle: request.dropoff['name'] ?? 'Destination',
                ),
              )),
          if (rideRequests.length > 3)
            Text(
              '... and ${rideRequests.length - 3} more',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],

        const SizedBox(height: 16),

        // View on map button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => MapScreen(
                    ridesData: ride,
                    userType: 'driver',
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

  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 16,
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
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
