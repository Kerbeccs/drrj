import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/driver_view_model.dart';
import '../widgets/driver_info_widget.dart';
import '../widgets/pending_rides_widget.dart';
import '../widgets/driver_rides_widget.dart';
import 'user_type_selection_screen.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  @override
  void initState() {
    super.initState();
    // Initialize driver view model
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final driverViewModel =
          Provider.of<DriverViewModel>(context, listen: false);
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);

      // Initialize driver data from logged-in user
      final currentUser = authViewModel.currentUser;
      driverViewModel.initializeFromUser(currentUser?.carNumber);

      driverViewModel.resetForm();
      driverViewModel.loadPendingRides();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Driver Dashboard',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          // Add this to handle overflow
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE3F2FD), Colors.white],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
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
                  child: Consumer<AuthViewModel>(
                    builder: (context, authViewModel, child) {
                      final currentUser = authViewModel.currentUser;
                      return Column(
                        children: [
                          const Icon(
                            Icons.directions_car,
                            size: 50,
                            color: Color(0xFF1976D2),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Welcome ${currentUser?.name ?? 'Driver'}!',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1976D2),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Phone: ${currentUser?.phone ?? ''}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          if (currentUser?.carNumber != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1976D2).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Car: ${currentUser!.carNumber}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1976D2),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Driver Info Widget
                const DriverInfoWidget(),
                const SizedBox(height: 16),

                // Driver Assigned Rides Widget
                const DriverRidesWidget(),
                const SizedBox(height: 16),

                // Pending Rides Widget
                const PendingRidesWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogout() {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final driverViewModel =
        Provider.of<DriverViewModel>(context, listen: false);

    driverViewModel.stopLocationTracking();
    authViewModel.logout();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const UserTypeSelectionScreen()),
      (route) => false,
    );
  }
}
