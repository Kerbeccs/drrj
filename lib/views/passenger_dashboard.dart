import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/passenger_view_model.dart';
import '../widgets/ride_request_widget.dart';
import '../widgets/passenger_ride_status_widget.dart';
import 'user_type_selection_screen.dart';

class PassengerDashboard extends StatefulWidget {
  const PassengerDashboard({super.key});

  @override
  State<PassengerDashboard> createState() => _PassengerDashboardState();
}

class _PassengerDashboardState extends State<PassengerDashboard> {
  @override
  void initState() {
    super.initState();
    // Initialize passenger view model
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final passengerViewModel =
          Provider.of<PassengerViewModel>(context, listen: false);
      passengerViewModel.resetForm();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Passenger Dashboard',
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE3F2FD), Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            // Add this to handle overflow
            padding: const EdgeInsets.all(16.0),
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
                  child: Column(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 50,
                        color: Color(0xFF1976D2),
                      ),
                      const SizedBox(height: 12),
                      Consumer<AuthViewModel>(
                        builder: (context, authViewModel, child) {
                          final currentUser = authViewModel.currentUser;
                          return Text(
                            'Welcome ${currentUser?.name ?? 'Passenger'}!',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1976D2),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Phone: ${Provider.of<AuthViewModel>(context).currentUser?.phone ?? ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Passenger Ride Status Widget
                const PassengerRideStatusWidget(),
                const SizedBox(height: 16),

                // Ride Request Widget
                const RideRequestWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogout() {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    authViewModel.logout();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const UserTypeSelectionScreen()),
      (route) => false,
    );
  }
}
