import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rides_model.dart';
import '../view_models/map_view_model.dart';

class MapScreen extends StatefulWidget {
  final RidesModel ridesData;
  final String userType; // 'driver' or 'passenger'

  const MapScreen({
    super.key,
    required this.ridesData,
    required this.userType,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mapViewModel = Provider.of<MapViewModel>(context, listen: false);
      mapViewModel.loadRideDetails(widget.ridesData);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.userType == 'driver' ? 'Driver Route Map' : 'Your Ride Route',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final mapViewModel =
                  Provider.of<MapViewModel>(context, listen: false);
              mapViewModel.loadRideDetails(widget.ridesData);
            },
          ),
        ],
      ),
      body: Consumer<MapViewModel>(
        builder: (context, mapViewModel, child) {
          if (mapViewModel.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading route details...'),
                ],
              ),
            );
          }

          if (mapViewModel.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    mapViewModel.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      mapViewModel.loadRideDetails(widget.ridesData);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Route Summary Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Icon(
                          widget.userType == 'driver'
                              ? Icons.drive_eta
                              : Icons.directions,
                          color: const Color(0xFF1976D2),
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.userType == 'driver'
                              ? 'Your Assigned Rides'
                              : 'Your Ride Details',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Start Location
                    _buildLocationItem(
                      icon: Icons.my_location,
                      iconColor: Colors.green,
                      title: 'Start Location',
                      subtitle: 'Driver starting point',
                      coordinates:
                          '${widget.ridesData.startLatitude.toStringAsFixed(6)}, ${widget.ridesData.startLongitude.toStringAsFixed(6)}',
                    ),

                    const SizedBox(height: 12),

                    // Ride Destinations
                    if (mapViewModel.rideRequests.isNotEmpty) ...[
                      const Text(
                        'Destinations:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1976D2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...mapViewModel.rideRequests.asMap().entries.map((entry) {
                        final index = entry.key;
                        final ride = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildLocationItem(
                            icon: Icons.location_on,
                            iconColor: Colors.red,
                            title:
                                '${index + 1}. ${ride.dropoff['name'] ?? 'Destination'}',
                            subtitle: ride.dropoff['formattedAddress'] ??
                                'Unknown address',
                            coordinates: 'Passenger: ${ride.passengerPhone}',
                            isDestination: true,
                          ),
                        );
                      }),
                    ],

                    const SizedBox(height: 16),

                    // Status and Info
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
                                  'Status: ${widget.ridesData.status.toUpperCase()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1976D2),
                                  ),
                                ),
                                Text(
                                  '${mapViewModel.rideRequests.length} ride(s) assigned',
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
                  ],
                ),
              ),

              // Google Maps Route Display
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildRouteMap(mapViewModel),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLocationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String coordinates,
    bool isDestination = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  coordinates,
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        isDestination ? const Color(0xFF1976D2) : Colors.grey,
                    fontWeight:
                        isDestination ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteMap(MapViewModel mapViewModel) {
    if (mapViewModel.rideRequests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No route data available',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // For now, show a detailed route summary with Google Maps URLs
    return Container(
      color: Colors.grey[50],
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1976D2),
            child: const Row(
              children: [
                Icon(Icons.route, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Route Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Route points
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Start location
                _buildRoutePoint(
                  icon: Icons.my_location,
                  iconColor: Colors.green,
                  title: 'Start Location (Driver)',
                  subtitle: 'Driver starting point',
                  coordinates:
                      '${widget.ridesData.startLatitude.toStringAsFixed(6)}, ${widget.ridesData.startLongitude.toStringAsFixed(6)}',
                  onTap: () => _openInGoogleMaps(widget.ridesData.startLatitude,
                      widget.ridesData.startLongitude, 'Driver Start Location'),
                ),

                // Route line
                Container(
                  margin: const EdgeInsets.only(left: 20),
                  height: 30,
                  child: const VerticalDivider(
                    color: Color(0xFF1976D2),
                    thickness: 2,
                  ),
                ),

                // Destinations
                ...mapViewModel.rideRequests.asMap().entries.map((entry) {
                  final index = entry.key;
                  final ride = entry.value;
                  final isLast = index == mapViewModel.rideRequests.length - 1;

                  return Column(
                    children: [
                      _buildRoutePoint(
                        icon: Icons.location_on,
                        iconColor: Colors.red,
                        title:
                            '${index + 1}. ${ride.dropoff['name'] ?? 'Destination'}',
                        subtitle: ride.dropoff['formattedAddress'] ??
                            'Unknown address',
                        coordinates: 'Passenger: ${ride.passengerPhone}',
                        onTap: () => _openInGoogleMaps(
                            ride.dropoff['geometry']['lat'].toDouble(),
                            ride.dropoff['geometry']['lng'].toDouble(),
                            ride.dropoff['name'] ?? 'Destination ${index + 1}'),
                      ),
                      if (!isLast)
                        Container(
                          margin: const EdgeInsets.only(left: 20),
                          height: 30,
                          child: const VerticalDivider(
                            color: Color(0xFF1976D2),
                            thickness: 2,
                          ),
                        ),
                    ],
                  );
                }),

                const SizedBox(height: 20),

                // Full route button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openFullRouteInGoogleMaps(mapViewModel),
                    icon: const Icon(Icons.directions),
                    label: const Text('Open Full Route in Google Maps'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutePoint({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String coordinates,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    coordinates,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF1976D2),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new,
              color: Color(0xFF1976D2),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _openInGoogleMaps(double lat, double lng, String label) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    // You can use url_launcher package to open this URL
    print('Opening Google Maps: $url for $label');
    // For now, just show a snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Opening $label in Google Maps'),
          action: SnackBarAction(
            label: 'Copy URL',
            onPressed: () {
              // Copy URL to clipboard
              print('URL: $url');
            },
          ),
        ),
      );
    }
  }

  void _openFullRouteInGoogleMaps(MapViewModel mapViewModel) {
    final startLat = widget.ridesData.startLatitude;
    final startLng = widget.ridesData.startLongitude;

    // Create waypoints for all destinations
    final waypoints = mapViewModel.rideRequests
        .map((ride) =>
            '${ride.dropoff['geometry']['lat']},${ride.dropoff['geometry']['lng']}')
        .join('|');

    final url =
        'https://www.google.com/maps/dir/?api=1&origin=$startLat,$startLng&destination=$startLat,$startLng&waypoints=$waypoints&travelmode=driving';

    print('Opening full route in Google Maps: $url');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Opening full route in Google Maps'),
          action: SnackBarAction(
            label: 'Copy URL',
            onPressed: () {
              print('Full route URL: $url');
            },
          ),
        ),
      );
    }
  }
}
