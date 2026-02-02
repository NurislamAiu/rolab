import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../admin/data/repositories/admin_repository_impl.dart';
import '../../../admin/domain/usecases/get_employees.dart';
import '../providers/admin_provider.dart';

class EmployeeListScreen extends StatelessWidget {
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AdminProvider(
        getEmployees: GetEmployees(AdminRepositoryImpl()),
      )..fetchEmployees(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Employee List'),
        ),
        body: Consumer<AdminProvider>(
          builder: (context, provider, child) {
            if (provider.state == AdminState.loading) {
              return const Center(child: CircularProgressIndicator());
            } else if (provider.state == AdminState.error) {
              return Center(child: Text(provider.errorMessage));
            } else if (provider.state == AdminState.loaded) {
              return ListView.builder(
                itemCount: provider.employees.length,
                itemBuilder: (context, index) {
                  final employee = provider.employees[index];
                  return ListTile(
                    title: Text(employee.name),
                    subtitle: Text(employee.email),
                  );
                },
              );
            } else {
              return const Center(child: Text('Press a button to fetch employees'));
            }
          },
        ),
      ),
    );
  }
}
