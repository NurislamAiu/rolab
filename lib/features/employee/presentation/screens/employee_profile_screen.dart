import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import 'employee_attendance_screen.dart';
import 'package:rolab/features/auth/presentation/screens/login_screen.dart'; // For logout navigation

class EmployeeProfileScreen extends StatelessWidget {
  const EmployeeProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EmployeeProvider>(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    // We build the Scaffold here to have a consistent background color
    return Scaffold(
      body: Builder(
        builder: (context) {
          if (provider.profileState == DataState.loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (provider.profileState == DataState.error) {
            return Center(child: Text(provider.errorMessage));
          } else if (provider.profileState == DataState.loaded && provider.profile != null) {
            final profile = provider.profile!;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  // 1. Profile Header
                  _buildProfileHeader(context, profile.name, profile.email),
                  const SizedBox(height: 32),

                  // 2. Info Sections
                  _buildInfoCard(
                    context,
                    title: 'Workplace Details',
                    icon: Icons.business,
                    children: [
                      _buildInfoTile(context, icon: Icons.location_on_outlined, title: 'Location', subtitle: '${profile.workplace.latitude}, ${profile.workplace.longitude}'),
                      _buildInfoTile(context, icon: Icons.circle_outlined, title: 'Geofence Radius', subtitle: '${profile.workplace.radius} meters'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    context,
                    title: 'Schedule',
                    icon: Icons.schedule,
                    children: [
                      _buildInfoTile(context, icon: Icons.access_time, title: 'Start Time', subtitle: profile.schedule.startTime),
                      _buildInfoTile(context, icon: Icons.access_time_filled, title: 'End Time', subtitle: profile.schedule.endTime),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // 3. Actions Section
                  _buildActionsCard(context, provider),

                  // 4. Logout Button
                   const SizedBox(height: 24),
                  _buildLogoutButton(context),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No profile data.'));
          }
        },
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, String name, String email) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Text(
            name.substring(0, 1),
            style: textTheme.headlineLarge?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        const SizedBox(height: 16),
        Text(name, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        Text(email, style: textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required IconData icon, required List<Widget> children}) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(title, style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context, {required IconData icon, required String title, required String subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade500, size: 20),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
              Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, EmployeeProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(Icons.history, color: Theme.of(context).colorScheme.primary),
        title: const Text('View Attendance History', style: TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: provider,
                child: const EmployeeAttendanceScreen(),
              ),
            ),
          );
        },
      ),
    );
  }

   Widget _buildLogoutButton(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red,
        side: const BorderSide(color: Colors.red),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      ),
      onPressed: () {
        // Navigate back to Login Screen and remove all previous routes
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      },
    );
  }
}
