import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../attendance/data/repositories/attendance_repository_impl.dart';
import '../../../attendance/domain/usecases/get_attendance_history.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../domain/usecases/get_my_profile.dart';
import '../providers/employee_provider.dart';
import 'employee_attendance_screen.dart';
import 'employee_profile_screen.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    _HomeTab(),
    EmployeeProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EmployeeProvider(
        getMyProfile: GetMyProfile(EmployeeRepositoryImpl()),
        getAttendanceHistory: GetAttendanceHistory(AttendanceRepositoryImpl()),
      )..fetchEmployeeProfile(),
      child: Scaffold(
        body: _widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Consumer<EmployeeProvider>(
      builder: (context, provider, child) {
        if (provider.profileState == DataState.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.profile == null) {
          return const Center(child: Text('Could not load profile.'));
        }

        final profile = provider.profile!;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 80,
            elevation: 0,
            backgroundColor: Colors.transparent,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome Back', style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                Text(profile.name, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: CircleAvatar(
                  child: Text(profile.name.substring(0, 1)),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroStatusCard(context),
                const SizedBox(height: 24),
                Text("Today's Activity", style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildTodayActivity(context),
                const SizedBox(height: 24),
                Text("My Location", style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildLocationMap(context, profile.workplace),
                const SizedBox(height: 24),
                _buildQuickActions(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroStatusCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [colors.primary, colors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(color: colors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('You are Checked In', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
              Text('Since 08:55 AM', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.8))),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildTodayActivity(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: 0.75, // 6 out of 8 hours
                  strokeWidth: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                ),
                Center(
                  child: Text(
                    '6.0h',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(context, Icons.login, 'Arrival', '08:55 AM'),
              const SizedBox(height: 12),
              _buildInfoRow(context, Icons.schedule, 'Schedule', '09:00 - 17:30'),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildLocationMap(BuildContext context, workplace) {
    final colors = Theme.of(context).colorScheme;
    final workplaceLatLng = LatLng(workplace.latitude, workplace.longitude);
    final currentLocation = LatLng(workplace.latitude + 0.001, workplace.longitude + 0.001);

    return SizedBox(
      height: 200,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: workplaceLatLng,
            initialZoom: 15.0,
          ),
          children: [
            TileLayer(
              // Correct, modern URL template for OpenStreetMap
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // It's good practice to provide a user agent
              userAgentPackageName: 'com.example.rolab',
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: workplaceLatLng,
                  radius: workplace.radius,
                  useRadiusInMeter: true,
                  color: colors.primary.withOpacity(0.2),
                  borderColor: colors.primary,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  width: 80.0,
                  height: 80.0,
                  point: workplaceLatLng,
                  child: Icon(Icons.business, color: colors.primary, size: 40),
                ),
                Marker(
                  width: 80.0,
                  height: 80.0,
                  point: currentLocation,
                  child: Icon(Icons.person_pin_circle, color: colors.secondary, size: 40),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
            Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            context,
            icon: Icons.history,
            label: 'Attendance',
            onTap: () {
              final provider = Provider.of<EmployeeProvider>(context, listen: false);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: provider, child: const EmployeeAttendanceScreen())),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionCard(
            context,
            icon: Icons.show_chart,
            label: 'My KPI',
            onTap: () {
              // Placeholder for KPI screen
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
