import 'package:flutter/material.dart';
import '../models/app_user.dart';
import 'report_screen.dart';
import 'create_employee_screen.dart';
import 'manage_employees_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppUser user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = <Widget>[
      ReportScreen(user: widget.user),     // Query page
      const CreateEmployeeScreen(),        // Create EPC (all roles)
      const ManageEmployeesScreen(),       // Manage with internal tabs
    ];

    final navs = const <NavigationDestination>[
      NavigationDestination(icon: Icon(Icons.table_chart_outlined), label: 'Report'),
      NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Create'),
      NavigationDestination(icon: Icon(Icons.manage_accounts_outlined), label: 'Manage'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.user.username} (${widget.user.role})'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        destinations: navs,
        onDestinationSelected: (i) => setState(() => _tab = i),
      ),
    );
  }
}