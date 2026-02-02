import 'package:background_fetch/background_fetch.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:rolab/background_service.dart';
import '../../../attendance/data/repositories/attendance_repository_impl.dart';
import '../../../attendance/domain/entities/attendance_log.dart';
import '../../../attendance/domain/usecases/add_attendance_log.dart';
import '../../../attendance/domain/usecases/get_attendance_history.dart';
import '../../../attendance/domain/usecases/get_today_attendance.dart';
import '../../../attendance/domain/usecases/update_attendance_log.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../domain/usecases/get_my_profile.dart';
import '../providers/employee_provider.dart';
import 'employee_attendance_screen.dart';
import 'employee_profile_screen.dart';

class EmployeeHomeScreen extends StatefulWidget {
  final String employeeId;
  const EmployeeHomeScreen({super.key, required this.employeeId});
  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  int _selectedIndex = 0;
  
  @override
  void initState() {
    super.initState();
    _initBackgroundFetch();
  }

  Future<void> _initBackgroundFetch() async {
    // Configure BackgroundFetch
    try {
      int status = await BackgroundFetch.configure(
        BackgroundFetchConfig(
          minimumFetchInterval: 15, // <-- minutes
          stopOnTerminate: false,
          enableHeadless: true,
          startOnBoot: true,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresStorageNotLow: false,
          requiresDeviceIdle: false,
          requiredNetworkType: NetworkType.ANY,
        ),
        (String taskId) async {  // <-- Event handler for foreground tasks
          print("[BackgroundFetch] Event received $taskId");
          await _performBackgroundCheck();
          BackgroundFetch.finish(taskId);
        },
        (String taskId) async {  // <-- Task timeout handler
          print("[BackgroundFetch] TASK TIMEOUT taskId: $taskId");
          BackgroundFetch.finish(taskId);
        },
      );
      print('[BackgroundFetch] configure success: $status');
    } catch (e) {
      print("[BackgroundFetch] configure ERROR: $e");
    }

    if (!mounted) return;
  }
  
  final List<Widget> _widgetOptions = const <Widget>[
    _HomeTab(),
    EmployeeProfileScreen(),
  ];
  
  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final employeeRepository = EmployeeRepositoryImpl(FirebaseFirestore.instance);
    final attendanceRepository = AttendanceRepositoryImpl(FirebaseFirestore.instance);
    
    return ChangeNotifierProvider(
      create: (_) => EmployeeProvider(
        getMyProfile: GetMyProfile(employeeRepository),
        getAttendanceHistory: GetAttendanceHistory(attendanceRepository),
        addAttendanceLog: AddAttendanceLog(attendanceRepository),
        getTodayAttendance: GetTodayAttendance(attendanceRepository),
        updateAttendanceLog: UpdateAttendanceLog(attendanceRepository),
        employeeId: widget.employeeId,
      ),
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
    final provider = context.watch<EmployeeProvider>();

    if (provider.profileState == DataState.loading) return const Center(child: CircularProgressIndicator());
    if (provider.profile == null) return const Center(child: Text('Could not load profile.'));
    
    final profile = provider.profile!;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome Back', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
            Text(profile.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(child: Text(profile.name.substring(0, 1))),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchEmployeeProfile(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroStatusCard(context, provider.todayLog),
              const SizedBox(height: 24),
              Text("Today's Activity", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTodayActivity(context, provider),
              const SizedBox(height: 24),
              Text("My Location", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildLocationMap(context, profile.workplace),
              const SizedBox(height: 24),
              _buildQuickActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStatusCard(BuildContext context, AttendanceLog? todayLog) {
    final colors = Theme.of(context).colorScheme;
    final bool isCheckedIn = todayLog != null && todayLog.departureTime == null;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: isCheckedIn ? [colors.primary, colors.secondary] : [Colors.grey.shade500, Colors.grey.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Icon(isCheckedIn ? Icons.location_on : Icons.location_off, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isCheckedIn ? 'You are Checked In' : 'You are Checked Out',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              if (isCheckedIn && todayLog?.arrivalTime != null)
                Text(
                  'Since ${DateFormat.jm().format(todayLog!.arrivalTime)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.8)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodayActivity(BuildContext context, EmployeeProvider provider) {
    final schedule = provider.profile!.schedule;
    final workedDuration = provider.workedDuration;
    final arrivalTime = provider.todayLog?.arrivalTime != null ? DateFormat.jm().format(provider.todayLog!.arrivalTime) : "Not yet";
    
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
                CircularProgressIndicator(value: 0.7, strokeWidth: 8, backgroundColor: Colors.grey.shade200),
                Center(
                  child: Text(
                    '${(workedDuration.inMinutes / 60).toStringAsFixed(1)}h',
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
              _buildInfoRow(context, Icons.login, 'Arrival', arrivalTime),
              const SizedBox(height: 12),
              _buildInfoRow(context, Icons.schedule, 'Schedule', '${schedule.startTime} - ${schedule.endTime}'),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildLocationMap(BuildContext context, workplace) {
    final workplaceLatLng = LatLng(workplace.latitude, workplace.longitude);
    return SizedBox(
      height: 200,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: FlutterMap(
          options: MapOptions(initialCenter: workplaceLatLng, initialZoom: 15.0),
          children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.rolab'),
            CircleLayer(circles: [CircleMarker(point: workplaceLatLng, radius: workplace.radius, useRadiusInMeter: true, color: Theme.of(context).colorScheme.primary.withOpacity(0.2), borderColor: Theme.of(context).colorScheme.primary, borderStrokeWidth: 2)]),
            MarkerLayer(markers: [
              Marker(width: 80.0, height: 80.0, point: workplaceLatLng, child: Icon(Icons.business, color: Theme.of(context).colorScheme.primary, size: 40)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
        Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
      ]),
    ]);
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(children: [
      Expanded(child: _buildActionCard(context, icon: Icons.history, label: 'Attendance', onTap: () {
        final provider = Provider.of<EmployeeProvider>(context, listen: false);
        Navigator.push(context, MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: provider, child: const EmployeeAttendanceScreen())));
      })),
      const SizedBox(width: 16),
      Expanded(child: _buildActionCard(context, icon: Icons.show_chart, label: 'My KPI', onTap: () {})),
    ]);
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Theme.of(context).cardColor, border: Border.all(color: Colors.grey.shade200)),
        child: Column(children: [
          Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
